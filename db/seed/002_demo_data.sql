\set ON_ERROR_STOP on

SET search_path TO car_market, public;

-- Новые автомобили: 800 предложений по всем версиям, комплектациям и цветам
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
        + (source.n % 7) * 10000,
        2
    ),
    CURRENT_TIMESTAMP - make_interval(days => (source.n % 90) + 1),
    CASE
        WHEN source.n > 600 THEN 'active'
        WHEN source.n <= 240 THEN 'sold'
        WHEN source.n % 13 = 0 THEN 'reserved'
        WHEN source.n % 29 = 0 THEN 'removed'
        ELSE 'active'
    END::car_market.listing_status
FROM generate_series(1, 800) AS source(n)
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
    OFFSET ((source.n - 1) % (
        SELECT count(*)
        FROM version_trims available
        WHERE available.version_id = v.version_id
    ))
    LIMIT 1
) AS selected_trim
CROSS JOIN LATERAL (
    SELECT vc.color_id, vc.price_modifier AS color_modifier
    FROM version_colors vc
    WHERE vc.version_id = v.version_id
    ORDER BY vc.color_id
    OFFSET ((source.n + 2) % (
        SELECT count(*)
        FROM version_colors available
        WHERE available.version_id = v.version_id
    ))
    LIMIT 1
) AS selected_color;

-- Подержанные автомобили: 1200 объявлений с реалистичным возрастом и пробегом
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
    round(
        v.base_price * GREATEST(
            0.20,
            0.95
            - 0.06 * (2025 - least(2025, v.release_year + (source.n % 2)))
            - 0.0000015 * (
                CASE
                    WHEN source.n % 97 = 0 THEN 310000 + (source.n % 40000)
                    ELSE (
                        (2026 - least(2025, v.release_year + (source.n % 2))) * 18000
                        + (source.n * 7919) % 90000
                    )
                END
            )
            - 0.03 * (10 - (1 + source.n % 10))
        ),
        2
    ),
    CASE
        WHEN source.n % 97 = 0 THEN 310000 + (source.n % 40000)
        ELSE (
            (2026 - least(2025, v.release_year + (source.n % 2))) * 18000
            + (source.n * 7919) % 90000
        )
    END::integer,
    (source.n % 7)::smallint,
    (1 + source.n % 10)::smallint,
    CURRENT_TIMESTAMP - make_interval(days => (source.n % 180) + 1),
    CASE
        WHEN source.n <= 300 THEN 'sold'
        WHEN source.n % 19 = 0 THEN 'removed'
        WHEN source.n % 23 = 0 THEN 'reserved'
        ELSE 'active'
    END::car_market.listing_status
FROM generate_series(1, 1200) AS source(n)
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
    OFFSET ((source.n - 1) % (
        SELECT count(*)
        FROM version_trims available
        WHERE available.version_id = v.version_id
    ))
    LIMIT 1
) AS selected_trim
CROSS JOIN LATERAL (
    SELECT vc.color_id
    FROM version_colors vc
    WHERE vc.version_id = v.version_id
    ORDER BY vc.color_id
    OFFSET ((source.n + 2) % (
        SELECT count(*)
        FROM version_colors available
        WHERE available.version_id = v.version_id
    ))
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

INSERT INTO used_price_history (used_car_id, changed_at, price, reason)
SELECT
    uc.used_car_id,
    least(CURRENT_TIMESTAMP, uc.listed_at + interval '30 days'),
    uc.current_price,
    'Подтверждение цены после осмотра'
FROM used_cars uc
WHERE uc.used_car_id % 3 = 0;

-- Покупатели с реальными русскими именами и уникальными телефонами
WITH first_names (name, gender) AS (
    VALUES
        ('Александр', 'm'),
        ('Дмитрий', 'm'),
        ('Максим', 'm'),
        ('Сергей', 'm'),
        ('Андрей', 'm'),
        ('Алексей', 'm'),
        ('Артём', 'm'),
        ('Илья', 'm'),
        ('Кирилл', 'm'),
        ('Михаил', 'm'),
        ('Никита', 'm'),
        ('Роман', 'm'),
        ('Владислав', 'm'),
        ('Егор', 'm'),
        ('Павел', 'm'),
        ('Анна', 'f'),
        ('Елена', 'f'),
        ('Ольга', 'f'),
        ('Наталья', 'f'),
        ('Мария', 'f'),
        ('Ирина', 'f'),
        ('Татьяна', 'f'),
        ('Светлана', 'f'),
        ('Юлия', 'f'),
        ('Екатерина', 'f'),
        ('Анастасия', 'f'),
        ('Дарья', 'f'),
        ('Виктория', 'f'),
        ('Полина', 'f'),
        ('Ксения', 'f')
),
last_names (name, gender) AS (
    VALUES
        ('Смирнов', 'm'),
        ('Иванов', 'm'),
        ('Кузнецов', 'm'),
        ('Попов', 'm'),
        ('Соколов', 'm'),
        ('Лебедев', 'm'),
        ('Козлов', 'm'),
        ('Новиков', 'm'),
        ('Морозов', 'm'),
        ('Петров', 'm'),
        ('Смирнова', 'f'),
        ('Иванова', 'f'),
        ('Кузнецова', 'f'),
        ('Попова', 'f'),
        ('Соколова', 'f'),
        ('Лебедева', 'f'),
        ('Козлова', 'f'),
        ('Новикова', 'f'),
        ('Морозова', 'f'),
        ('Петрова', 'f')
),
buyer_names AS (
    SELECT
        fn.name || ' ' || ln.name AS full_name,
        row_number() OVER (ORDER BY fn.name, ln.name) AS n
    FROM first_names fn
    JOIN last_names ln ON ln.gender = fn.gender
)
INSERT INTO buyers (name, phone)
SELECT
    full_name,
    '+7 (9'
        || lpad(((10 + n % 90)::int)::text, 2, '0')
        || ') '
        || lpad(n::text, 3, '0')
        || '-'
        || lpad(((n / 100)::int)::text, 2, '0')
        || '-'
        || lpad(((n % 100)::int)::text, 2, '0')
FROM buyer_names;

-- Продажи новых автомобилей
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
    ((sale_number - 1) % (SELECT count(*) FROM buyers)) + 1,
    offer_id,
    'new',
    least(CURRENT_TIMESTAMP, listed_at + interval '7 days'),
    final_price
FROM sold_new_offers;

-- Продажи подержанных автомобилей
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
    ((sale_number + 239) % (SELECT count(*) FROM buyers)) + 1,
    used_car_id,
    'used',
    least(CURRENT_TIMESTAMP, listed_at + interval '14 days'),
    current_price
FROM sold_used_cars;
