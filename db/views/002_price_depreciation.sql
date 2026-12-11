\set ON_ERROR_STOP on

SET search_path TO car_market, public;

CREATE OR REPLACE VIEW price_drop_dynamics_view AS
WITH car_metrics AS (
    SELECT
        b.name AS brand_name,
        cm.name AS model_name,
        mv.base_price,
        uc.current_price,
        uc.mileage,
        GREATEST(EXTRACT(YEAR FROM CURRENT_DATE) - uc.manufacture_year, 1) AS age_years,
        ((mv.base_price - uc.current_price) / mv.base_price) * 100 AS loss_percent
    FROM used_cars uc
    JOIN model_versions mv ON mv.version_id = uc.version_id
    JOIN car_models cm ON cm.model_id = mv.model_id
    JOIN brands b ON b.brand_id = cm.brand_id
    WHERE mv.base_price > 0
)
SELECT
    brand_name AS "Марка",
    model_name AS "Модель",
    ROUND(AVG(base_price), 2) AS "Средняя цена новой",
    ROUND(AVG(current_price), 2) AS "Средняя цена б/у",
    ROUND(AVG(age_years), 1) AS "Средний возраст (лет)",
    ROUND(AVG(mileage), 0) AS "Средний пробег (км)",
    ROUND(AVG(loss_percent / age_years), 2) AS "Потеря цены в год (%)",
    ROUND(AVG((loss_percent / GREATEST(mileage, 1000)) * 1000), 2) AS "Потеря цены на 1000 км (%)"
FROM car_metrics
GROUP BY brand_name, model_name
ORDER BY ROUND(AVG(loss_percent / age_years), 2) DESC;

COMMENT ON VIEW price_drop_dynamics_view IS
    'Скорость падения цен на б/у автомобили с учётом возраста и пробега';
