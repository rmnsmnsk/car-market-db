\set ON_ERROR_STOP on

SET search_path TO car_market, public;

CREATE OR REPLACE FUNCTION find_used_alternatives(
    p_offer_id BIGINT
)
RETURNS TABLE (
    used_car_id BIGINT,
    brand_name TEXT,
    model_name TEXT,
    version_name TEXT,
    manufacture_year SMALLINT,
    mileage INTEGER,
    used_price NUMERIC,
    new_car_price NUMERIC,
    price_difference NUMERIC
)
LANGUAGE sql
STABLE
AS $$
    WITH target AS (
        SELECT
            nco.offer_id,
            nco.final_price AS target_price,
            mv.model_id
        FROM new_car_offers nco
        JOIN model_versions mv ON mv.version_id = nco.version_id
        WHERE nco.offer_id = p_offer_id
    )
    SELECT
        uc.used_car_id,
        b.name::text,
        cm.name::text,
        mv.version_name::text,
        uc.manufacture_year,
        uc.mileage,
        uc.current_price,
        target.target_price,
        ABS(uc.current_price - target.target_price)
    FROM target
    JOIN model_versions mv ON mv.model_id = target.model_id
    JOIN used_cars uc ON uc.version_id = mv.version_id
    JOIN car_models cm ON cm.model_id = mv.model_id
    JOIN brands b ON b.brand_id = cm.brand_id
    WHERE uc.status = 'active'
      AND uc.mileage <= 100000
      AND uc.manufacture_year >= EXTRACT(YEAR FROM CURRENT_DATE) - 5
    ORDER BY ABS(uc.current_price - target.target_price), uc.used_car_id
    LIMIT 10;
$$;

COMMENT ON FUNCTION find_used_alternatives(BIGINT) IS
    'До 10 ближайших по цене б/у альтернатив для нового автомобиля по offer_id';

-- Представление для всех новых предложений. Для конкретного автомобиля:
-- SELECT * FROM v_used_alternatives WHERE offer_id = 23;
CREATE OR REPLACE VIEW v_used_alternatives AS
SELECT
    nco.offer_id,
    alternatives.*
FROM new_car_offers nco
CROSS JOIN LATERAL find_used_alternatives(nco.offer_id) AS alternatives;

COMMENT ON VIEW v_used_alternatives IS
    'Б/у альтернативы для новых автомобилей; фильтровать по offer_id';
