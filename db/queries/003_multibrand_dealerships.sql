\set ON_ERROR_STOP on

SET search_path TO car_market, public;

SELECT
    d.name AS dealership,
    d.city,
    count(DISTINCT db.brand_id) AS brand_count
FROM dealerships d
JOIN dealership_brands db ON db.dealership_id = d.dealership_id
GROUP BY d.dealership_id, d.name, d.city
HAVING count(DISTINCT db.brand_id) >= 3
ORDER BY brand_count DESC, d.name;
