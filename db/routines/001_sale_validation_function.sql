\set ON_ERROR_STOP on

SET search_path TO car_market, public;

-- Проверка возможности продажи б/у автомобиля.
-- Возвращает решение и причину отказа.
CREATE OR REPLACE FUNCTION check_used_car_sale(
    p_used_car_id BIGINT,
    p_proposed_price NUMERIC
)
RETURNS TABLE (can_sell BOOLEAN, reason TEXT) AS $$
DECLARE
    v_owner_count INT;
    v_condition_rating SMALLINT;
    v_mileage INT;
    v_current_price NUMERIC;
    v_price_diff NUMERIC;
BEGIN
    IF p_proposed_price IS NULL THEN
        RETURN QUERY SELECT FALSE, 'Не указана предполагаемая цена продажи';
        RETURN;
    END IF;

    SELECT owner_count, condition_rating, mileage, current_price
    INTO v_owner_count, v_condition_rating, v_mileage, v_current_price
    FROM used_cars
    WHERE used_car_id = p_used_car_id;

    IF NOT FOUND THEN
        RETURN QUERY SELECT FALSE, 'Автомобиль с указанным ID не найден';
        RETURN;
    END IF;

    IF v_owner_count > 5 THEN
        RETURN QUERY SELECT FALSE, 'У автомобиля более 5 владельцев';
        RETURN;
    END IF;

    IF v_condition_rating < 3 THEN
        RETURN QUERY SELECT FALSE, 'Рейтинг состояния ниже 3';
        RETURN;
    END IF;

    IF v_mileage > 300000 THEN
        RETURN QUERY SELECT FALSE, 'Пробег превышает 300 000 км';
        RETURN;
    END IF;

    IF NULLIF(v_current_price, 0) IS NOT NULL THEN
        v_price_diff := ABS(p_proposed_price - v_current_price) / v_current_price;
        IF v_price_diff > 0.30 THEN
            RETURN QUERY SELECT FALSE, 'Цена продажи отличается от рыночной более чем на 30%';
            RETURN;
        END IF;
    END IF;

    RETURN QUERY SELECT TRUE, 'Можно продавать';
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION check_used_car_sale(BIGINT, NUMERIC) IS
    'Проверяет историю б/у автомобиля перед продажей';
