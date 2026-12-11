\set ON_ERROR_STOP on

BEGIN;

SET search_path TO car_market, public;

\echo '1. Проверка функции check_used_car_sale'
DO $$
DECLARE
    v_id BIGINT;
    v_price NUMERIC;
    v_can_sell BOOLEAN;
    v_reason TEXT;
BEGIN
    -- Более 5 владельцев
    SELECT used_car_id, current_price
    INTO v_id, v_price
    FROM used_cars
    WHERE status = 'active' AND owner_count > 5
    ORDER BY used_car_id
    LIMIT 1;

    IF v_id IS NULL THEN
        RAISE EXCEPTION 'В данных нет автомобиля с более чем 5 владельцами';
    END IF;

    SELECT can_sell, reason INTO v_can_sell, v_reason
    FROM check_used_car_sale(v_id, v_price);

    IF v_can_sell OR v_reason <> 'У автомобиля более 5 владельцев' THEN
        RAISE EXCEPTION 'Не сработала проверка количества владельцев: %', v_reason;
    END IF;

    -- Состояние ниже 3
    SELECT used_car_id, current_price
    INTO v_id, v_price
    FROM used_cars
    WHERE status = 'active' AND condition_rating < 3
    ORDER BY used_car_id
    LIMIT 1;

    IF v_id IS NULL THEN
        RAISE EXCEPTION 'В данных нет автомобиля с состоянием ниже 3';
    END IF;

    SELECT can_sell, reason INTO v_can_sell, v_reason
    FROM check_used_car_sale(v_id, v_price);

    IF v_can_sell OR v_reason <> 'Рейтинг состояния ниже 3' THEN
        RAISE EXCEPTION 'Не сработала проверка состояния: %', v_reason;
    END IF;

    -- Пробег больше 300 000 км
    SELECT used_car_id, current_price
    INTO v_id, v_price
    FROM used_cars
    WHERE status = 'active' AND mileage > 300000
    ORDER BY used_car_id
    LIMIT 1;

    IF v_id IS NULL THEN
        RAISE EXCEPTION 'В данных нет автомобиля с пробегом более 300 000 км';
    END IF;

    SELECT can_sell, reason INTO v_can_sell, v_reason
    FROM check_used_car_sale(v_id, v_price);

    IF v_can_sell OR v_reason <> 'Пробег превышает 300 000 км' THEN
        RAISE EXCEPTION 'Не сработала проверка пробега: %', v_reason;
    END IF;

    -- Цена отличается более чем на 30%
    SELECT used_car_id, current_price
    INTO v_id, v_price
    FROM used_cars
    WHERE status = 'active'
      AND owner_count <= 5
      AND condition_rating >= 3
      AND mileage <= 300000
    ORDER BY used_car_id
    LIMIT 1;

    IF v_id IS NULL THEN
        RAISE EXCEPTION 'В данных нет подходящего автомобиля для проверки цены';
    END IF;

    SELECT can_sell, reason INTO v_can_sell, v_reason
    FROM check_used_car_sale(v_id, v_price * 1.31);

    IF v_can_sell OR v_reason NOT LIKE '%30%' THEN
        RAISE EXCEPTION 'Не сработала проверка цены: %', v_reason;
    END IF;

    -- Корректная продажа
    SELECT can_sell, reason INTO v_can_sell, v_reason
    FROM check_used_car_sale(v_id, v_price);

    IF NOT v_can_sell THEN
        RAISE EXCEPTION 'Корректная продажа не прошла проверку: %', v_reason;
    END IF;
END;
$$;

\echo '2. Проверка процедуры check_used_car_sale_procedure'
DO $$
DECLARE
    v_id BIGINT;
    v_price NUMERIC;
BEGIN
    SELECT used_car_id, current_price
    INTO v_id, v_price
    FROM used_cars
    WHERE status = 'active' AND owner_count > 5
    ORDER BY used_car_id
    LIMIT 1;

    CALL check_used_car_sale_procedure(v_id, v_price);

    SELECT used_car_id, current_price
    INTO v_id, v_price
    FROM used_cars
    WHERE status = 'active'
      AND owner_count <= 5
      AND condition_rating >= 3
      AND mileage <= 300000
    ORDER BY used_car_id
    LIMIT 1;

    CALL check_used_car_sale_procedure(v_id, v_price);
END;
$$;

\echo '3. Проверка триггера продаж'
DO $$
DECLARE
    v_buyer_id BIGINT;
    v_offer_id BIGINT;
    v_offer_price NUMERIC;
    v_used_car_id BIGINT;
    v_used_price NUMERIC;
    v_blocked BOOLEAN := FALSE;
BEGIN
    SELECT buyer_id INTO v_buyer_id FROM buyers ORDER BY buyer_id LIMIT 1;

    -- Новый автомобиль должен продаваться без проверки истории
    SELECT offer_id, final_price
    INTO v_offer_id, v_offer_price
    FROM new_car_offers
    WHERE status = 'active'
    ORDER BY offer_id
    LIMIT 1;

    INSERT INTO sales (buyer_id, new_offer_id, sale_type, sold_at, sale_price)
    VALUES (v_buyer_id, v_offer_id, 'new', CURRENT_TIMESTAMP, v_offer_price);

    -- Корректная продажа б/у автомобиля должна проходить
    SELECT used_car_id, current_price
    INTO v_used_car_id, v_used_price
    FROM used_cars
    WHERE status = 'active'
      AND owner_count <= 5
      AND condition_rating >= 3
      AND mileage <= 300000
    ORDER BY used_car_id
    LIMIT 1;

    INSERT INTO sales (buyer_id, used_car_id, sale_type, sold_at, sale_price)
    VALUES (v_buyer_id, v_used_car_id, 'used', CURRENT_TIMESTAMP, v_used_price);

    -- Некорректная продажа б/у автомобиля должна блокироваться
    SELECT used_car_id, current_price
    INTO v_used_car_id, v_used_price
    FROM used_cars
    WHERE status = 'active' AND owner_count > 5
    ORDER BY used_car_id
    LIMIT 1;

    BEGIN
        INSERT INTO sales (buyer_id, used_car_id, sale_type, sold_at, sale_price)
        VALUES (v_buyer_id, v_used_car_id, 'used', CURRENT_TIMESTAMP, v_used_price);
    EXCEPTION
        WHEN raise_exception THEN
            v_blocked := TRUE;
    END;

    IF NOT v_blocked THEN
        RAISE EXCEPTION 'Триггер не заблокировал некорректную продажу б/у автомобиля';
    END IF;
END;
$$;

\echo '4. Проверка процедуры снижения цены'
SET client_min_messages = warning;

DO $$
DECLARE
    v_old_car BIGINT;
    v_old_price NUMERIC;
    v_new_expected NUMERIC;
    v_recent_car BIGINT;
    v_recent_price NUMERIC;
    v_fresh_car BIGINT;
    v_fresh_price NUMERIC;
    v_history_count INTEGER;
BEGIN
    -- Автомобиль, который должен подешеветь: в продаже 61 день, цена менялась 31 день назад
    SELECT used_car_id, current_price
    INTO v_old_car, v_old_price
    FROM used_cars
    WHERE status = 'active'
      AND used_car_id NOT IN (
          SELECT used_car_id FROM sales WHERE used_car_id IS NOT NULL
      )
    ORDER BY used_car_id
    LIMIT 1;

    IF v_old_car IS NULL THEN
        RAISE EXCEPTION 'Нет активного автомобиля для проверки снижения цены';
    END IF;

    UPDATE used_cars
    SET listed_at = CURRENT_TIMESTAMP - INTERVAL '61 days'
    WHERE used_car_id = v_old_car;

    DELETE FROM used_price_history WHERE used_car_id = v_old_car;

    INSERT INTO used_price_history (used_car_id, changed_at, price, reason)
    VALUES (
        v_old_car,
        CURRENT_TIMESTAMP - INTERVAL '31 days',
        v_old_price,
        'Тестовая подготовка истории'
    );

    -- Автомобиль, цена которого менялась недавно: снижать нельзя
    SELECT used_car_id, current_price
    INTO v_recent_car, v_recent_price
    FROM used_cars
    WHERE status = 'active'
      AND used_car_id <> v_old_car
      AND used_car_id NOT IN (
          SELECT used_car_id FROM sales WHERE used_car_id IS NOT NULL
      )
    ORDER BY used_car_id
    LIMIT 1;

    IF v_recent_car IS NULL THEN
        RAISE EXCEPTION 'Нет второго активного автомобиля для проверки';
    END IF;

    UPDATE used_cars
    SET listed_at = CURRENT_TIMESTAMP - INTERVAL '61 days'
    WHERE used_car_id = v_recent_car;

    DELETE FROM used_price_history WHERE used_car_id = v_recent_car;

    INSERT INTO used_price_history (used_car_id, changed_at, price, reason)
    VALUES (
        v_recent_car,
        CURRENT_TIMESTAMP,
        v_recent_price,
        'Недавнее изменение цены'
    );

    -- Автомобиль, который в продаже менее 60 дней: снижать нельзя
    SELECT used_car_id, current_price
    INTO v_fresh_car, v_fresh_price
    FROM used_cars
    WHERE status = 'active'
      AND used_car_id NOT IN (v_old_car, v_recent_car)
      AND used_car_id NOT IN (
          SELECT used_car_id FROM sales WHERE used_car_id IS NOT NULL
      )
    ORDER BY used_car_id
    LIMIT 1;

    IF v_fresh_car IS NULL THEN
        RAISE EXCEPTION 'Нет третьего активного автомобиля для проверки';
    END IF;

    UPDATE used_cars
    SET listed_at = CURRENT_TIMESTAMP - INTERVAL '20 days'
    WHERE used_car_id = v_fresh_car;

    DELETE FROM used_price_history WHERE used_car_id = v_fresh_car;

    v_new_expected := round(v_old_price * 0.93, 2);

    CALL apply_auto_discount_procedure();

    IF NOT EXISTS (
        SELECT 1
        FROM used_cars
        WHERE used_car_id = v_old_car
          AND current_price = v_new_expected
    ) THEN
        RAISE EXCEPTION 'Цена залежавшегося автомобиля не снижена на 7%%';
    END IF;

    SELECT count(*) INTO v_history_count
    FROM used_price_history
    WHERE used_car_id = v_old_car
      AND price = v_new_expected
      AND reason LIKE 'Автоснижение цены на 7%';

    IF v_history_count <> 1 THEN
        RAISE EXCEPTION 'В истории цен нет одной записи о снижении на 7%% (найдено %)', v_history_count;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM used_cars
        WHERE used_car_id = v_recent_car
          AND current_price <> v_recent_price
    ) THEN
        RAISE EXCEPTION 'Снижена цена автомобиля, который недавно менял цену';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM used_cars
        WHERE used_car_id = v_fresh_car
          AND current_price <> v_fresh_price
    ) THEN
        RAISE EXCEPTION 'Снижена цена автомобиля, находящегося в продаже менее 60 дней';
    END IF;
END;
$$;

SET client_min_messages = notice;

ROLLBACK;

\echo 'Все проверки процедур и триггеров успешно пройдены.';
