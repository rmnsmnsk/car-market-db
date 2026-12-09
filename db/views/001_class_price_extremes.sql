\set ON_ERROR_STOP on

SET search_path TO car_market, public;

CREATE OR REPLACE VIEW v_class_price_extremes AS
WITH ranked_offers AS (
    SELECT
        ct.type_id,
        ct.name AS car_class,
        b.name AS brand,
        cm.name AS model,
        nco.final_price,
        row_number() OVER (
            PARTITION BY ct.type_id
            ORDER BY nco.final_price DESC, nco.offer_id
        ) AS most_expensive_rank,
        row_number() OVER (
            PARTITION BY ct.type_id
            ORDER BY nco.final_price, nco.offer_id
        ) AS cheapest_rank
    FROM new_car_offers nco
    JOIN model_versions mv ON mv.version_id = nco.version_id
    JOIN car_models cm ON cm.model_id = mv.model_id
    JOIN brands b ON b.brand_id = cm.brand_id
    JOIN car_types ct ON ct.type_id = cm.type_id
    WHERE nco.status = 'active'
)
SELECT
    car_class,
    max(final_price) FILTER (
        WHERE most_expensive_rank = 1
    ) AS most_expensive_price,
    max(brand) FILTER (
        WHERE most_expensive_rank = 1
    ) AS most_expensive_brand,
    max(model) FILTER (
        WHERE most_expensive_rank = 1
    ) AS most_expensive_model,
    max(final_price) FILTER (
        WHERE cheapest_rank = 1
    ) AS cheapest_price,
    max(brand) FILTER (
        WHERE cheapest_rank = 1
    ) AS cheapest_brand,
    max(model) FILTER (
        WHERE cheapest_rank = 1
    ) AS cheapest_model
FROM ranked_offers
GROUP BY type_id, car_class;

COMMENT ON VIEW v_class_price_extremes IS
    'Самые дорогие и дешёвые активные предложения новых автомобилей по классам';
