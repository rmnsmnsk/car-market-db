\set ON_ERROR_STOP on

SET search_path TO car_market, public;

CREATE OR REPLACE FUNCTION discount_used_cars_for_new_version()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    WITH affected_cars AS (
        SELECT
            uc.used_car_id,
            round(uc.current_price * 0.95, 2) AS discounted_price
        FROM used_cars uc
        JOIN model_versions existing_version
          ON existing_version.version_id = uc.version_id
        WHERE existing_version.model_id = NEW.model_id
          AND uc.status IN ('active', 'reserved')
    ),
    updated_cars AS (
        UPDATE used_cars uc
        SET current_price = affected_cars.discounted_price
        FROM affected_cars
        WHERE uc.used_car_id = affected_cars.used_car_id
        RETURNING uc.used_car_id, uc.current_price
    )
    INSERT INTO used_price_history (
        used_car_id,
        changed_at,
        price,
        reason
    )
    SELECT
        updated_cars.used_car_id,
        CURRENT_TIMESTAMP,
        updated_cars.current_price,
        format(
            'Снижение на 5%% после выпуска новой версии %s (%s)',
            NEW.version_name,
            NEW.release_year
        )
    FROM updated_cars;

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS model_version_discount_used_cars
    ON model_versions;

CREATE TRIGGER model_version_discount_used_cars
AFTER INSERT ON model_versions
FOR EACH ROW
EXECUTE FUNCTION discount_used_cars_for_new_version();

COMMENT ON FUNCTION discount_used_cars_for_new_version() IS
    'Снижает на 5% цены непроданных б/у автомобилей при выпуске новой версии модели';
