\set ON_ERROR_STOP on

SET search_path TO car_market, public;

CREATE OR REPLACE PROCEDURE check_used_car_sale_procedure(
    p_used_car_id BIGINT,
    p_proposed_price NUMERIC
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_can_sell BOOLEAN;
    v_reason TEXT;
BEGIN
    SELECT can_sell, reason
    INTO v_can_sell, v_reason
    FROM check_used_car_sale(p_used_car_id, p_proposed_price);

    IF v_can_sell THEN
        RAISE NOTICE 'можно: %', v_reason;
    ELSE
        RAISE NOTICE 'нельзя: %', v_reason;
    END IF;
END;
$$;

COMMENT ON PROCEDURE check_used_car_sale_procedure(BIGINT, NUMERIC) IS
    'Печатает вердикт по продаже б/у автомобиля и причину отказа';

-- Примеры вызова:
-- CALL check_used_car_sale_procedure(302, 2817280.01);
-- CALL check_used_car_sale_procedure(307, 4530116.80);
