\set ON_ERROR_STOP on

SET search_path TO car_market, public;

-- Триггер проверяет только продажи б/у автомобилей.
CREATE OR REPLACE FUNCTION trg_check_sale_before_insert()
RETURNS TRIGGER AS $$
DECLARE
    v_can_sell BOOLEAN;
    v_reason TEXT;
BEGIN
    IF NEW.sale_type <> 'used' THEN
        RETURN NEW;
    END IF;

    SELECT can_sell, reason
    INTO v_can_sell, v_reason
    FROM check_used_car_sale(NEW.used_car_id, NEW.sale_price);

    IF NOT v_can_sell THEN
        RAISE EXCEPTION 'Продажа заблокирована. Причина: %', v_reason;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS before_sale_insert ON sales;

CREATE TRIGGER before_sale_insert
BEFORE INSERT ON sales
FOR EACH ROW
EXECUTE FUNCTION trg_check_sale_before_insert();

COMMENT ON FUNCTION trg_check_sale_before_insert() IS
    'Блокирует продажу б/у автомобиля, если проверка перед продажей не пройдена';
