\set ON_ERROR_STOP on

SET search_path TO car_market, public;

SELECT b.name AS brand_name,
cm.name AS model,
MIN(uc.current_price) AS min_price,
MAX(uc.current_price) AS max_price
FROM used_cars uc
JOIN model_versions mv ON mv.version_id = uc.version_id
JOIN car_models cm ON cm.model_id = mv.model_id
JOIN brands b ON b.brand_id = cm.brand_id
GROUP BY b.brand_id, 
cm.name,
cm.model_id
HAVING  MAX(uc.current_price) >= 2 * MIN(uc.current_price)