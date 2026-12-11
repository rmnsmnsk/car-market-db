\set ON_ERROR_STOP on

SET search_path TO car_market, public;

INSERT INTO car_types (name, base_equipment, min_price, max_price)
VALUES
    ('Представительский', 'Кожаный салон, климат-контроль, расширенные системы безопасности', 4000000, 25000000),
    ('Внедорожник', 'Полный привод, увеличенный дорожный просвет, защита днища', 1200000, 15000000),
    ('Мини', 'Кондиционер, городские системы помощи водителю', 700000, 3500000),
    ('Спортивный', 'Спортивные сиденья, усиленные тормоза, адаптивная подвеска', 3000000, 20000000),
    ('Седан', 'Кондиционер, ABS, подушки безопасности', 900000, 10000000),
    ('Универсал', 'Увеличенный багажник, рейлинги, складываемый задний ряд', 1000000, 9000000),
    ('Хэтчбек', 'Кондиционер, складываемый задний ряд, камера заднего вида', 800000, 5000000);

INSERT INTO brands (name)
VALUES
    ('Toyota'),
    ('BMW'),
    ('Mercedes-Benz'),
    ('Audi'),
    ('Lada'),
    ('Kia'),
    ('Hyundai'),
    ('Porsche'),
    ('Renault'),
    ('Ford'),
    ('Volkswagen'),
    ('Nissan'),
    ('Mazda'),
    ('Honda'),
    ('Skoda'),
    ('Volvo'),
    ('Tesla'),
    ('Jeep'),
    ('Land Rover'),
    ('Genesis');

CREATE TEMP TABLE seed_model_catalog (
    brand_name text NOT NULL,
    type_name text NOT NULL,
    model_name text NOT NULL,
    price_position smallint NOT NULL
);

INSERT INTO seed_model_catalog (brand_name, type_name, model_name, price_position)
VALUES
    ('Toyota', 'Внедорожник', 'Land Cruiser', 8),
    ('Toyota', 'Представительский', 'Century', 7),
    ('Toyota', 'Седан', 'Camry', 4),
    ('Toyota', 'Хэтчбек', 'Corolla Hatchback', 4),
    ('Toyota', 'Внедорожник', 'RAV4', 2),
    ('Toyota', 'Спортивный', 'Supra', 4),

    ('BMW', 'Внедорожник', 'X5', 6),
    ('BMW', 'Внедорожник', 'X7', 10),
    ('BMW', 'Представительский', '7 Series', 10),
    ('BMW', 'Спортивный', 'M4', 6),
    ('BMW', 'Седан', '3 Series', 6),
    ('BMW', 'Седан', '5 Series', 8),

    ('Mercedes-Benz', 'Внедорожник', 'G-Class', 10),
    ('Mercedes-Benz', 'Внедорожник', 'GLE', 7),
    ('Mercedes-Benz', 'Представительский', 'S-Class', 9),
    ('Mercedes-Benz', 'Спортивный', 'AMG GT', 8),
    ('Mercedes-Benz', 'Седан', 'E-Class', 7),
    ('Mercedes-Benz', 'Седан', 'C-Class', 5),

    ('Audi', 'Внедорожник', 'Q7', 6),
    ('Audi', 'Внедорожник', 'Q8', 7),
    ('Audi', 'Представительский', 'A8', 8),
    ('Audi', 'Спортивный', 'RS5', 5),
    ('Audi', 'Седан', 'A6', 7),
    ('Audi', 'Седан', 'A4', 5),

    ('Lada', 'Внедорожник', 'Niva Travel', 1),
    ('Lada', 'Внедорожник', 'Niva Legend', 1),
    ('Lada', 'Седан', 'Vesta', 1),
    ('Lada', 'Седан', 'Granta', 1),
    ('Lada', 'Универсал', 'Largus', 1),

    ('Kia', 'Внедорожник', 'Sportage', 4),
    ('Kia', 'Внедорожник', 'Sorento', 3),
    ('Kia', 'Представительский', 'K9', 3),
    ('Kia', 'Седан', 'Rio', 2),
    ('Kia', 'Хэтчбек', 'Ceed', 3),
    ('Kia', 'Седан', 'K5', 4),

    ('Hyundai', 'Внедорожник', 'Palisade', 4),
    ('Hyundai', 'Внедорожник', 'Santa Fe', 3),
    ('Hyundai', 'Представительский', 'Grandeur', 2),
    ('Hyundai', 'Седан', 'Solaris', 2),
    ('Hyundai', 'Хэтчбек', 'i30', 3),
    ('Hyundai', 'Внедорожник', 'Tucson', 2),

    ('Porsche', 'Внедорожник', 'Cayenne', 7),
    ('Porsche', 'Внедорожник', 'Macan', 5),
    ('Porsche', 'Представительский', 'Panamera', 6),
    ('Porsche', 'Спортивный', '911', 10),
    ('Porsche', 'Спортивный', 'Taycan', 8),
    ('Porsche', 'Спортивный', '718 Cayman', 7),

    ('Renault', 'Внедорожник', 'Duster', 2),
    ('Renault', 'Седан', 'Logan', 1),
    ('Renault', 'Хэтчбек', 'Sandero', 1),
    ('Renault', 'Мини', 'Twingo', 2),

    ('Ford', 'Внедорожник', 'Explorer', 4),
    ('Ford', 'Внедорожник', 'Bronco', 4),
    ('Ford', 'Седан', 'Mondeo', 3),
    ('Ford', 'Хэтчбек', 'Focus', 3),
    ('Ford', 'Спортивный', 'Mustang', 3),

    ('Volkswagen', 'Внедорожник', 'Touareg', 7),
    ('Volkswagen', 'Внедорожник', 'Tiguan', 3),
    ('Volkswagen', 'Представительский', 'Phaeton', 4),
    ('Volkswagen', 'Хэтчбек', 'Golf', 4),
    ('Volkswagen', 'Универсал', 'Passat Variant', 5),
    ('Volkswagen', 'Седан', 'Arteon', 5),

    ('Nissan', 'Внедорожник', 'Patrol', 8),
    ('Nissan', 'Внедорожник', 'X-Trail', 4),
    ('Nissan', 'Представительский', 'Teana', 1),
    ('Nissan', 'Хэтчбек', 'Qashqai', 4),
    ('Nissan', 'Спортивный', 'Z', 4),

    ('Mazda', 'Внедорожник', 'CX-5', 4),
    ('Mazda', 'Внедорожник', 'CX-9', 5),
    ('Mazda', 'Седан', 'Mazda6', 3),
    ('Mazda', 'Хэтчбек', 'Mazda3', 3),
    ('Mazda', 'Спортивный', 'MX-5', 1),

    ('Honda', 'Внедорожник', 'CR-V', 4),
    ('Honda', 'Внедорожник', 'Pilot', 5),
    ('Honda', 'Седан', 'Accord', 4),
    ('Honda', 'Хэтчбек', 'Civic', 4),
    ('Honda', 'Спортивный', 'NSX', 7),

    ('Skoda', 'Внедорожник', 'Kodiaq', 4),
    ('Skoda', 'Внедорожник', 'Karoq', 3),
    ('Skoda', 'Седан', 'Octavia', 3),
    ('Skoda', 'Универсал', 'Superb Combi', 4),
    ('Skoda', 'Хэтчбек', 'Fabia', 2),

    ('Volvo', 'Внедорожник', 'XC90', 6),
    ('Volvo', 'Внедорожник', 'XC60', 4),
    ('Volvo', 'Седан', 'S90', 6),
    ('Volvo', 'Универсал', 'V90', 5),

    ('Tesla', 'Внедорожник', 'Model Y', 4),
    ('Tesla', 'Внедорожник', 'Model X', 6),
    ('Tesla', 'Седан', 'Model S', 7),
    ('Tesla', 'Седан', 'Model 3', 4),
    ('Tesla', 'Спортивный', 'Roadster', 9),

    ('Jeep', 'Внедорожник', 'Grand Cherokee', 4),
    ('Jeep', 'Внедорожник', 'Wrangler', 5),
    ('Jeep', 'Внедорожник', 'Compass', 2),

    ('Land Rover', 'Внедорожник', 'Range Rover', 10),
    ('Land Rover', 'Внедорожник', 'Defender', 6),
    ('Land Rover', 'Внедорожник', 'Discovery', 5),

    ('Genesis', 'Представительский', 'G90', 5),
    ('Genesis', 'Седан', 'G80', 6),
    ('Genesis', 'Седан', 'G70', 5);

INSERT INTO car_models (brand_id, type_id, name)
SELECT b.brand_id, t.type_id, catalog.model_name
FROM seed_model_catalog catalog
JOIN brands b ON b.name = catalog.brand_name
JOIN car_types t ON t.name = catalog.type_name;

CREATE TEMP TABLE seed_model_fuel (
    brand_name text NOT NULL,
    model_name text NOT NULL,
    fuel_type text NOT NULL
);

INSERT INTO seed_model_fuel (brand_name, model_name, fuel_type)
VALUES
    ('Toyota', 'Camry', 'hybrid'),
    ('Toyota', 'RAV4', 'hybrid'),
    ('Kia', 'Sorento', 'hybrid'),
    ('Hyundai', 'Santa Fe', 'hybrid'),
    ('Hyundai', 'Tucson', 'hybrid'),
    ('Volvo', 'XC90', 'hybrid'),
    ('Volvo', 'XC60', 'hybrid'),
    ('BMW', 'X5', 'hybrid'),
    ('Toyota', 'Land Cruiser', 'diesel'),
    ('Mercedes-Benz', 'GLE', 'diesel'),
    ('BMW', 'X7', 'diesel'),
    ('Audi', 'Q7', 'diesel'),
    ('Volkswagen', 'Touareg', 'diesel'),
    ('Ford', 'Explorer', 'diesel'),
    ('Jeep', 'Grand Cherokee', 'diesel'),
    ('Land Rover', 'Defender', 'diesel'),
    ('Land Rover', 'Discovery', 'diesel'),
    ('Tesla', 'Model Y', 'electric'),
    ('Tesla', 'Model X', 'electric'),
    ('Tesla', 'Model S', 'electric'),
    ('Tesla', 'Model 3', 'electric'),
    ('Tesla', 'Roadster', 'electric'),
    ('Porsche', 'Taycan', 'electric');

INSERT INTO model_versions (
    model_id,
    version_name,
    release_year,
    horsepower,
    engine_volume,
    fuel_type,
    transmission_type,
    drive_type,
    base_price
)
SELECT
    m.model_id,
    CASE
        WHEN spec.fuel_type = 'electric' THEN
            CASE years.release_year
                WHEN 2021 THEN 'Long Range'
                ELSE 'Performance'
            END
        WHEN spec.fuel_type = 'hybrid' THEN spec.engine_volume::text || ' Hybrid'
        WHEN spec.fuel_type = 'diesel' THEN spec.engine_volume::text || ' TDI'
        WHEN spec.transmission_type = 'manual' THEN spec.engine_volume::text || ' MT'
        WHEN spec.transmission_type = 'robotic' THEN spec.engine_volume::text || ' DCT'
        ELSE spec.engine_volume::text || ' AT'
    END,
    years.release_year,
    spec.horsepower,
    CASE
        WHEN spec.fuel_type = 'electric' THEN NULL
        ELSE spec.engine_volume
    END,
    spec.fuel_type::car_market.fuel_type,
    spec.transmission_type::car_market.transmission_type,
    spec.drive_type::car_market.drive_type,
    round(
        (
            t.min_price
            + (t.max_price - t.min_price) * (catalog.price_position - 1) / 9.0
        )
        * CASE years.release_year
            WHEN 2021 THEN 0.92
            ELSE 1.0
        END,
        2
    )
FROM seed_model_catalog catalog
JOIN brands b ON b.name = catalog.brand_name
JOIN car_models m
    ON m.brand_id = b.brand_id
   AND m.name = catalog.model_name
JOIN car_types t ON t.name = catalog.type_name
LEFT JOIN seed_model_fuel fuel
    ON fuel.brand_name = catalog.brand_name
   AND fuel.model_name = catalog.model_name
CROSS JOIN (VALUES (2021::smallint), (2024::smallint)) AS years(release_year)
CROSS JOIN LATERAL (
    SELECT
        COALESCE(fuel.fuel_type, 'petrol') AS fuel_type,
        CASE
            WHEN COALESCE(fuel.fuel_type, 'petrol') = 'electric' THEN NULL
            WHEN COALESCE(fuel.fuel_type, 'petrol') = 'hybrid' THEN 2.0
            WHEN COALESCE(fuel.fuel_type, 'petrol') = 'diesel'
                THEN least(3.0, round(1.6 + catalog.price_position * 0.15, 1))
            WHEN t.name = 'Спортивный'
                THEN least(5.0, round(2.0 + catalog.price_position * 0.30, 1))
            WHEN t.name = 'Внедорожник'
                THEN least(4.0, round(1.8 + catalog.price_position * 0.22, 1))
            WHEN t.name = 'Представительский'
                THEN least(4.5, round(2.0 + catalog.price_position * 0.25, 1))
            WHEN t.name = 'Мини'
                THEN least(1.6, round(1.0 + catalog.price_position * 0.10, 1))
            WHEN t.name = 'Хэтчбек'
                THEN least(2.5, round(1.2 + catalog.price_position * 0.15, 1))
            ELSE least(4.0, round(1.4 + catalog.price_position * 0.20, 1))
        END AS engine_volume,
        (
            CASE
                WHEN COALESCE(fuel.fuel_type, 'petrol') = 'electric'
                    THEN 300 + catalog.price_position * 25
                WHEN t.name = 'Мини' THEN 60 + catalog.price_position * 8
                WHEN t.name = 'Хэтчбек' THEN 80 + catalog.price_position * 12
                WHEN t.name = 'Седан' THEN 90 + catalog.price_position * 20
                WHEN t.name = 'Универсал' THEN 100 + catalog.price_position * 20
                WHEN t.name = 'Внедорожник' THEN 100 + catalog.price_position * 30
                WHEN t.name = 'Спортивный' THEN 200 + catalog.price_position * 40
                WHEN t.name = 'Представительский' THEN 150 + catalog.price_position * 30
            END
            + (years.release_year - 2021) * 2
        )::smallint AS horsepower,
        CASE
            WHEN COALESCE(fuel.fuel_type, 'petrol') = 'electric' THEN 'automatic'
            WHEN t.name = 'Спортивный'
             AND catalog.price_position >= 7
             AND m.model_id % 2 = 0 THEN 'robotic'
            WHEN t.name IN ('Мини', 'Хэтчбек')
             AND catalog.price_position <= 4
             AND m.model_id % 3 = 0 THEN 'manual'
            WHEN t.name IN ('Седан', 'Универсал')
             AND catalog.price_position <= 2
             AND m.model_id % 4 = 0 THEN 'manual'
            WHEN t.name = 'Внедорожник'
             AND catalog.price_position <= 2
             AND m.model_id % 5 = 0 THEN 'manual'
            WHEN m.model_id % 6 = 0 THEN 'robotic'
            ELSE 'automatic'
        END AS transmission_type,
        CASE
            WHEN t.name = 'Внедорожник' THEN 'all_wheel'
            WHEN t.name = 'Спортивный' THEN
                CASE WHEN catalog.price_position >= 8 THEN 'all_wheel' ELSE 'rear' END
            WHEN t.name = 'Представительский' THEN
                CASE WHEN catalog.price_position >= 7 THEN 'all_wheel' ELSE 'rear' END
            WHEN b.name IN ('BMW', 'Mercedes-Benz', 'Audi', 'Genesis', 'Tesla') THEN 'rear'
            ELSE 'front'
        END AS drive_type
) AS spec;

DROP TABLE seed_model_fuel;
DROP TABLE seed_model_catalog;

-- Реальные названия автомобильных цветов
INSERT INTO colors (name)
VALUES
    ('Белый'),
    ('Чёрный'),
    ('Серебристый'),
    ('Серый'),
    ('Красный'),
    ('Синий'),
    ('Зелёный'),
    ('Бежевый'),
    ('Жемчужно-белый'),
    ('Обсидиановый чёрный'),
    ('Платиновый серый'),
    ('Графитовый'),
    ('Мокрый асфальт'),
    ('Британский зелёный'),
    ('Вишнёвый'),
    ('Бордовый'),
    ('Коричневый'),
    ('Золотистый'),
    ('Оранжевый'),
    ('Голубой'),
    ('Хаки'),
    ('Изумрудный'),
    ('Медный'),
    ('Фиолетовый');

INSERT INTO trims (name, description)
VALUES
    ('Base', 'Базовая комплектация с минимально необходимым оснащением'),
    ('Comfort', 'Кондиционер, мультимедиа, подогрев сидений и системы помощи водителю'),
    ('Luxury', 'Премиальная отделка, кожаный салон и расширенный набор оборудования'),
    ('Sport', 'Спортивные сиденья, заниженная подвеска и расширенный обвес'),
    ('Premium', 'Кожаный салон, панорамная крыша и премиальная аудиосистема'),
    ('Executive', 'Максимальный комфорт для задних пассажиров и полный набор ассистентов'),
    ('GT Line', 'Спортивный внешний пакет при комфортной повседневной подвеске');

INSERT INTO version_colors (version_id, color_id, price_modifier)
SELECT
    v.version_id,
    c.color_id,
    round(
        v.base_price * CASE c.name
            WHEN 'Белый' THEN 0
            WHEN 'Чёрный' THEN 0
            WHEN 'Серебристый' THEN 0.015
            WHEN 'Серый' THEN 0.015
            WHEN 'Красный' THEN 0.02
            WHEN 'Синий' THEN 0.02
            WHEN 'Зелёный' THEN 0.02
            WHEN 'Бежевый' THEN 0.015
            WHEN 'Жемчужно-белый' THEN 0.03
            WHEN 'Обсидиановый чёрный' THEN 0.03
            WHEN 'Платиновый серый' THEN 0.025
            WHEN 'Графитовый' THEN 0.025
            WHEN 'Мокрый асфальт' THEN 0.02
            WHEN 'Британский зелёный' THEN 0.03
            WHEN 'Вишнёвый' THEN 0.025
            WHEN 'Бордовый' THEN 0.025
            WHEN 'Коричневый' THEN 0.02
            WHEN 'Золотистый' THEN 0.025
            WHEN 'Оранжевый' THEN 0.025
            WHEN 'Голубой' THEN 0.02
            WHEN 'Хаки' THEN 0.02
            WHEN 'Изумрудный' THEN 0.03
            WHEN 'Медный' THEN 0.025
            WHEN 'Фиолетовый' THEN 0.025
        END,
        2
    )
FROM model_versions v
CROSS JOIN colors c;

INSERT INTO version_trims (version_id, trim_id, price_modifier)
SELECT
    v.version_id,
    t.trim_id,
    round(
        v.base_price * CASE t.name
            WHEN 'Base' THEN 0
            WHEN 'Comfort' THEN 0.06
            WHEN 'Luxury' THEN 0.18
            WHEN 'Sport' THEN 0.10
            WHEN 'Premium' THEN 0.15
            WHEN 'Executive' THEN 0.22
            WHEN 'GT Line' THEN 0.12
        END,
        2
    )
FROM model_versions v
CROSS JOIN trims t;

INSERT INTO dealerships (name, city, address, rating)
VALUES
    ('АвтоПарк Центр', 'Москва', 'Ленинградское шоссе, 15', 4.8),
    ('Север Авто', 'Санкт-Петербург', 'Выборгское шоссе, 22', 4.6),
    ('Волга Моторс', 'Нижний Новгород', 'Московское шоссе, 105', 4.3),
    ('Урал Кар', 'Екатеринбург', 'улица Металлургов, 84', 4.5),
    ('Сибирь Авто', 'Новосибирск', 'Бердское шоссе, 61', 4.4),
    ('Казань Драйв', 'Казань', 'Оренбургский тракт, 209', 4.7),
    ('Дон Моторс', 'Ростов-на-Дону', 'проспект Шолохова, 235', 4.2),
    ('Кубань Авто', 'Краснодар', 'Ростовское шоссе, 14', 4.1),
    ('Самара Кар', 'Самара', 'Московское шоссе, 270', 4.3),
    ('Омск Авто', 'Омск', 'улица Лукашевича, 12', 4.0),
    ('Пермь Моторс', 'Пермь', 'шоссе Космонавтов, 316', 4.5),
    ('Воронеж Авто', 'Воронеж', 'Московский проспект, 116', 4.4),
    ('АвтоЛенд', 'Москва', 'Каширское шоссе, 12', 4.6),
    ('Балтика Моторс', 'Санкт-Петербург', 'Пулковское шоссе, 40', 4.5),
    ('Гранит Авто', 'Челябинск', 'Свердловский проспект, 51', 4.2),
    ('Уфа Кар', 'Уфа', 'проспект Октября, 158', 4.3);

INSERT INTO dealership_brands (dealership_id, brand_id)
SELECT
    d.dealership_id,
    ranked_brands.brand_id
FROM dealerships d
CROSS JOIN (
    SELECT
        brand_id,
        row_number() OVER (ORDER BY brand_id) AS position,
        count(*) OVER () AS brand_count
    FROM brands
) AS ranked_brands
WHERE d.dealership_id <= 12
  AND ranked_brands.position IN (
        ((d.dealership_id - 1) % ranked_brands.brand_count) + 1,
        (d.dealership_id % ranked_brands.brand_count) + 1,
        ((d.dealership_id + 1) % ranked_brands.brand_count) + 1,
        ((d.dealership_id + 2) % ranked_brands.brand_count) + 1
  );

INSERT INTO dealership_brands (dealership_id, brand_id)
SELECT d.dealership_id, b.brand_id
FROM (
    VALUES
        ('АвтоЛенд', 'Mazda'),
        ('АвтоЛенд', 'Honda'),
        ('Балтика Моторс', 'Skoda'),
        ('Балтика Моторс', 'Volvo'),
        ('Гранит Авто', 'Tesla'),
        ('Гранит Авто', 'Genesis'),
        ('Уфа Кар', 'Jeep'),
        ('Уфа Кар', 'Land Rover')
) AS source(dealership_name, brand_name)
JOIN dealerships d ON d.name = source.dealership_name
JOIN brands b ON b.name = source.brand_name;
