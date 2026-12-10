\set ON_ERROR_STOP on

SET search_path TO car_market, public;

INSERT INTO new_car_offers (
    dealership_id,
    version_id,
    trim_id,
    color_id,
    final_price,
    listed_at,
    status
)
SELECT
    selected_dealership.dealership_id,
    v.version_id,
    selected_trim.trim_id,
    selected_color.color_id,
    round(
        v.base_price
        + selected_trim.trim_modifier
        + selected_color.color_modifier
        + (source.n % 9) * 15000,
        2
    ),
    CURRENT_TIMESTAMP - make_interval(days => (source.n % 60) + 1),
    CASE
        WHEN source.n <= 80 THEN 'sold'
        WHEN source.n % 11 = 0 THEN 'reserved'
        WHEN source.n % 19 = 0 THEN 'removed'
        ELSE 'active'
    END::car_market.listing_status
FROM generate_series(1, 360) AS source(n)
JOIN model_versions v
    ON v.version_id = ((source.n - 1) % (SELECT count(*) FROM model_versions)) + 1
JOIN car_models m ON m.model_id = v.model_id
CROSS JOIN LATERAL (
    SELECT db.dealership_id
    FROM dealership_brands db
    WHERE db.brand_id = m.brand_id
    ORDER BY db.dealership_id
    OFFSET ((source.n - 1) % (
        SELECT count(*)
        FROM dealership_brands available
        WHERE available.brand_id = m.brand_id
    ))
    LIMIT 1
) AS selected_dealership
CROSS JOIN LATERAL (
    SELECT vt.trim_id, vt.price_modifier AS trim_modifier
    FROM version_trims vt
    WHERE vt.version_id = v.version_id
    ORDER BY vt.trim_id
    OFFSET ((source.n - 1) % 3)
    LIMIT 1
) AS selected_trim
CROSS JOIN LATERAL (
    SELECT vc.color_id, vc.price_modifier AS color_modifier
    FROM version_colors vc
    WHERE vc.version_id = v.version_id
    ORDER BY vc.color_id
    OFFSET ((source.n - 1) % 8)
    LIMIT 1
) AS selected_color;

INSERT INTO used_cars (
    dealership_id,
    version_id,
    trim_id,
    color_id,
    manufacture_year,
    current_price,
    mileage,
    owner_count,
    condition_rating,
    listed_at,
    status
)
SELECT
    selected_dealership.dealership_id,
    v.version_id,
    selected_trim.trim_id,
    selected_color.color_id,
    least(2025, v.release_year + (source.n % 2))::smallint,
    round(v.base_price * (0.35 + (source.n % 61) / 100.0), 2),
    ((source.n * 7919) % 360001)::integer,
    (source.n % 7)::smallint,
    (1 + source.n % 10)::smallint,
    CURRENT_TIMESTAMP - make_interval(days => (source.n % 120) + 1),
    CASE
        WHEN source.n <= 100 THEN 'sold'
        WHEN source.n % 17 = 0 THEN 'removed'
        WHEN source.n % 23 = 0 THEN 'reserved'
        ELSE 'active'
    END::car_market.listing_status
FROM generate_series(1, 600) AS source(n)
JOIN model_versions v
    ON v.version_id = ((source.n - 1) % (SELECT count(*) FROM model_versions)) + 1
JOIN car_models m ON m.model_id = v.model_id
CROSS JOIN LATERAL (
    SELECT db.dealership_id
    FROM dealership_brands db
    WHERE db.brand_id = m.brand_id
    ORDER BY db.dealership_id
    OFFSET ((source.n + 1) % (
        SELECT count(*)
        FROM dealership_brands available
        WHERE available.brand_id = m.brand_id
    ))
    LIMIT 1
) AS selected_dealership
CROSS JOIN LATERAL (
    SELECT vt.trim_id
    FROM version_trims vt
    WHERE vt.version_id = v.version_id
    ORDER BY vt.trim_id
    OFFSET ((source.n - 1) % 3)
    LIMIT 1
) AS selected_trim
CROSS JOIN LATERAL (
    SELECT vc.color_id
    FROM version_colors vc
    WHERE vc.version_id = v.version_id
    ORDER BY vc.color_id
    OFFSET ((source.n + 2) % 8)
    LIMIT 1
) AS selected_color;

INSERT INTO used_price_history (used_car_id, changed_at, price, reason)
SELECT
    uc.used_car_id,
    uc.listed_at,
    round(uc.current_price * 1.10, 2),
    'Начальная цена при размещении'
FROM used_cars uc;

INSERT INTO used_price_history (used_car_id, changed_at, price, reason)
SELECT
    uc.used_car_id,
    least(CURRENT_TIMESTAMP, uc.listed_at + interval '10 days'),
    uc.current_price,
    'Корректировка по состоянию рынка'
FROM used_cars uc;

INSERT INTO buyers (name, phone)
SELECT
    'Покупатель ' || lpad(source.n::text, 3, '0'),
    '+7900' || lpad(source.n::text, 7, '0')
FROM generate_series(1, 200) AS source(n);

WITH sold_new_offers AS (
    SELECT
        offer_id,
        final_price,
        listed_at,
        row_number() OVER (ORDER BY offer_id) AS sale_number
    FROM new_car_offers
    WHERE status = 'sold'
)
INSERT INTO sales (
    buyer_id,
    new_offer_id,
    sale_type,
    sold_at,
    sale_price
)
SELECT
    sale_number,
    offer_id,
    'new',
    least(CURRENT_TIMESTAMP, listed_at + interval '7 days'),
    final_price
FROM sold_new_offers;

WITH sold_used_cars AS (
    SELECT
        used_car_id,
        current_price,
        listed_at,
        row_number() OVER (ORDER BY used_car_id) AS sale_number
    FROM used_cars
    WHERE status = 'sold'
)
INSERT INTO sales (
    buyer_id,
    used_car_id,
    sale_type,
    sold_at,
    sale_price
)
SELECT
    80 + sale_number,
    used_car_id,
    'used',
    least(CURRENT_TIMESTAMP, listed_at + interval '14 days'),
    current_price
FROM sold_used_cars;
