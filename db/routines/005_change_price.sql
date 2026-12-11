\set ON_ERROR_STOP on

SET search_path TO car_market, public;

-- Автоматическое снижение цены на 7% для автомобилей:
--   * статус active;
--   * в продаже более 60 дней;
--   * цена не менялась последние 30 дней.
CREATE OR REPLACE FUNCTION apply_auto_discount()
RETURNS TABLE (
    car_id BIGINT,
    old_price NUMERIC,
    new_price NUMERIC
) AS $$
DECLARE
    r RECORD;
    v_new_price NUMERIC;
BEGIN
    FOR r IN
        SELECT
            uc.used_car_id,
            uc.current_price,
            uc.listed_at,
            COALESCE(MAX(ph.changed_at), uc.listed_at) AS last_price_change
        FROM used_cars uc
        LEFT JOIN used_price_history ph ON uc.used_car_id = ph.used_car_id
        WHERE
            uc.status = 'active'
            AND NOT EXISTS (
                SELECT 1
                FROM sales s
                WHERE s.used_car_id = uc.used_car_id
            )
            AND uc.listed_at <= CURRENT_TIMESTAMP - INTERVAL '60 days'
        GROUP BY uc.used_car_id, uc.current_price, uc.listed_at
        HAVING
            COALESCE(MAX(ph.changed_at), uc.listed_at) <= CURRENT_TIMESTAMP - INTERVAL '30 days'
    LOOP
        v_new_price := ROUND(r.current_price * 0.93, 2);

        UPDATE used_cars
        SET current_price = v_new_price
        WHERE used_car_id = r.used_car_id;

        INSERT INTO used_price_history (used_car_id, changed_at, price, reason)
        VALUES (
            r.used_car_id,
            CURRENT_TIMESTAMP,
            v_new_price,
            'Автоснижение цены на 7% (в продаже > 60 дней, без изменений > 30 дней)'
        );

        car_id := r.used_car_id;
        old_price := r.current_price;
        new_price := v_new_price;
        RETURN NEXT;
    END LOOP;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION apply_auto_discount() IS
    'Снижает на 7% цены залежавшихся б/у автомобилей и возвращает список изменений';


CREATE OR REPLACE PROCEDURE apply_auto_discount_procedure()
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
    v_count INTEGER := 0;
BEGIN
    FOR r IN SELECT * FROM apply_auto_discount() LOOP
        RAISE NOTICE 'Автомобиль %: % -> %', r.car_id, r.old_price, r.new_price;
        v_count := v_count + 1;
    END LOOP;

    RAISE NOTICE 'Скорректировано автомобилей: %', v_count;
END;
$$;

COMMENT ON PROCEDURE apply_auto_discount_procedure() IS
    'Печатает список б/у автомобилей, которым снижена цена на 7%';

-- Для демонстрации:
-- SELECT * FROM apply_auto_discount();
-- CALL apply_auto_discount_procedure();
