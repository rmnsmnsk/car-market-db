\set ON_ERROR_STOP on

BEGIN;

SET search_path TO car_market, public;

\echo '1. Проверка структуры и объёма данных'

DO $$
DECLARE
    table_record record;
    table_count integer := 0;
    row_count bigint;
    total_rows bigint := 0;
BEGIN
    FOR table_record IN
        SELECT table_name
        FROM information_schema.tables
        WHERE table_schema = 'car_market'
          AND table_type = 'BASE TABLE'
        ORDER BY table_name
    LOOP
        EXECUTE format(
            'SELECT count(*) FROM car_market.%I',
            table_record.table_name
        ) INTO row_count;

        table_count := table_count + 1;
        total_rows := total_rows + row_count;
    END LOOP;

    IF table_count <> 15 THEN
        RAISE EXCEPTION
            'Ожидалось 15 таблиц, найдено: %', table_count;
    END IF;

    IF total_rows::numeric / table_count < 100 THEN
        RAISE EXCEPTION
            'Среднее число строк на таблицу меньше 100: %',
            round(total_rows::numeric / table_count, 2);
    END IF;

    RAISE NOTICE
        'Таблиц: %, строк: %, в среднем: %',
        table_count,
        total_rows,
        round(total_rows::numeric / table_count, 2);
END;
$$;

\echo '2. Проверка основных ограничений'

DO $$
BEGIN
    BEGIN
        UPDATE used_cars
        SET current_price = -1
        WHERE used_car_id = (SELECT min(used_car_id) FROM used_cars);

        RAISE EXCEPTION 'Отрицательная цена не была отклонена';
    EXCEPTION
        WHEN check_violation THEN NULL;
    END;

    BEGIN
        UPDATE used_cars
        SET condition_rating = 11
        WHERE used_car_id = (SELECT min(used_car_id) FROM used_cars);

        RAISE EXCEPTION 'Некорректная оценка состояния не была отклонена';
    EXCEPTION
        WHEN check_violation THEN NULL;
    END;

    BEGIN
        UPDATE dealerships
        SET rating = 6
        WHERE dealership_id = (SELECT min(dealership_id) FROM dealerships);

        RAISE EXCEPTION 'Некорректный рейтинг салона не был отклонён';
    EXCEPTION
        WHEN check_violation THEN NULL;
    END;

    BEGIN
        UPDATE used_cars
        SET version_id = 999999999
        WHERE used_car_id = (SELECT min(used_car_id) FROM used_cars);

        RAISE EXCEPTION 'Несуществующая версия не была отклонена';
    EXCEPTION
        WHEN foreign_key_violation THEN NULL;
    END;

    BEGIN
        UPDATE sales
        SET new_offer_id = NULL,
            used_car_id = NULL
        WHERE sale_id = (SELECT min(sale_id) FROM sales);

        RAISE EXCEPTION 'Продажа без автомобиля не была отклонена';
    EXCEPTION
        WHEN check_violation THEN NULL;
    END;
END;
$$;

\echo '3. Проверка результатов запросов и представления'

DO $$
DECLARE
    matching_brand_count integer;
    multibrand_dealership_count integer;
    class_count integer;
BEGIN
    SELECT count(*)
    INTO matching_brand_count
    FROM (
        SELECT cm.brand_id
        FROM car_models cm
        JOIN car_types ct ON ct.type_id = cm.type_id
        GROUP BY cm.brand_id
        HAVING count(*) FILTER (WHERE ct.name = 'Внедорожник') > 0
           AND count(*) FILTER (WHERE ct.name = 'Представительский') > 0
    ) matching_brands;

    IF matching_brand_count <> 9 THEN
        RAISE EXCEPTION
            'Запрос 1 должен находить 9 марок, найдено: %',
            matching_brand_count;
    END IF;

    SELECT count(*)
    INTO multibrand_dealership_count
    FROM (
        SELECT dealership_id
        FROM dealership_brands
        GROUP BY dealership_id
        HAVING count(DISTINCT brand_id) >= 3
    ) multibrand_dealerships;

    IF multibrand_dealership_count <> 12 THEN
        RAISE EXCEPTION
            'Запрос 3 должен находить 12 салонов, найдено: %',
            multibrand_dealership_count;
    END IF;

    SELECT count(*)
    INTO class_count
    FROM v_class_price_extremes;

    IF class_count <> 7 THEN
        RAISE EXCEPTION
            'Представление должно возвращать 7 классов, найдено: %',
            class_count;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM v_class_price_extremes
        WHERE cheapest_price > most_expensive_price
           OR cheapest_brand IS NULL
           OR cheapest_model IS NULL
           OR most_expensive_brand IS NULL
           OR most_expensive_model IS NULL
    ) THEN
        RAISE EXCEPTION 'Представление содержит некорректные крайние цены';
    END IF;
END;
$$;

\echo '4. Проверка триггера выпуска новой версии'

CREATE TEMP TABLE trigger_prices_before ON COMMIT DROP AS
SELECT
    uc.used_car_id,
    uc.current_price
FROM used_cars uc
JOIN model_versions mv ON mv.version_id = uc.version_id
WHERE mv.model_id = 1
  AND uc.status IN ('active', 'reserved');

INSERT INTO model_versions (
    model_id,
    version_name,
    release_year,
    horsepower,
    engine_volume,
    fuel_type,
    transmission_type,
    drive_type,
    base_price
)
VALUES (
    1,
    'Schema Test Version',
    2099,
    200,
    2.0,
    'petrol',
    'automatic',
    'front',
    4000000
);

DO $$
DECLARE
    expected_count integer;
    history_count integer;
BEGIN
    SELECT count(*)
    INTO expected_count
    FROM trigger_prices_before;

    IF expected_count = 0 THEN
        RAISE EXCEPTION 'Для проверки триггера не найдено автомобилей';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM trigger_prices_before before_price
        JOIN used_cars uc USING (used_car_id)
        WHERE uc.current_price <>
              round(before_price.current_price * 0.95, 2)
    ) THEN
        RAISE EXCEPTION 'Триггер неверно изменил одну или несколько цен';
    END IF;

    SELECT count(*)
    INTO history_count
    FROM trigger_prices_before before_price
    JOIN used_price_history history USING (used_car_id)
    WHERE history.reason LIKE
          'Снижение на 5% после выпуска новой версии Schema Test Version%';

    IF history_count <> expected_count THEN
        RAISE EXCEPTION
            'Ожидалось записей истории: %, создано: %',
            expected_count,
            history_count;
    END IF;

    RAISE NOTICE 'Триггер корректно изменил % автомобилей', expected_count;
END;
$$;

ROLLBACK;

\echo 'Все проверки участника 1 успешно пройдены.'
