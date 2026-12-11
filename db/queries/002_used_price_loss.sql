\set ON_ERROR_STOP on

SET search_path TO car_market, public;

SELECT 
    b.name AS brand_name,             
    cm.name AS model_name,            
    mv.base_price AS new_car_price, 
    uc.current_price AS used_car_price,
    ROUND((mv.base_price - uc.current_price) / mv.base_price * 100, 2) AS loss_percentage
FROM used_cars uc
JOIN model_versions mv ON uc.version_id = mv.version_id
JOIN car_models cm ON mv.model_id = cm.model_id
JOIN brands b ON cm.brand_id = b.brand_id
WHERE ROUND((mv.base_price - uc.current_price) / mv.base_price * 100, 2) > 20;