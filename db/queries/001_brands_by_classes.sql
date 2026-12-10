\set ON_ERROR_STOP on

SET search_path TO car_market, public;

SELECT
    b.name AS brand,
    count(DISTINCT cm.model_id) FILTER (
        WHERE ct.name = 'Внедорожник'
    ) AS suv_model_count,
    count(DISTINCT cm.model_id) FILTER (
        WHERE ct.name = 'Представительский'
    ) AS executive_model_count
FROM brands b
JOIN car_models cm ON cm.brand_id = b.brand_id
JOIN car_types ct ON ct.type_id = cm.type_id
GROUP BY b.brand_id, b.name
HAVING count(DISTINCT cm.model_id) FILTER (
           WHERE ct.name = 'Внедорожник'
       ) > 0
   AND count(DISTINCT cm.model_id) FILTER (
           WHERE ct.name = 'Представительский'
       ) > 0
ORDER BY b.name;
