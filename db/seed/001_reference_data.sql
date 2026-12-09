\set ON_ERROR_STOP on

SET search_path TO car_market, public;

INSERT INTO car_types (name, base_equipment, min_price, max_price)
VALUES
    ('Представительский', 'Кожаный салон, климат-контроль, расширенные системы безопасности', 4000000, 15000000),
    ('Внедорожник', 'Полный привод, увеличенный дорожный просвет, защита днища', 2500000, 12000000),
    ('Мини', 'Кондиционер, городские системы помощи водителю', 1200000, 3000000),
    ('Спортивный', 'Спортивные сиденья, усиленные тормоза, адаптивная подвеска', 5000000, 25000000),
    ('Седан', 'Кондиционер, ABS, подушки безопасности', 1500000, 6000000),
    ('Универсал', 'Увеличенный багажник, рейлинги, складываемый задний ряд', 1800000, 7000000),
    ('Хэтчбек', 'Кондиционер, складываемый задний ряд, камера заднего вида', 1300000, 5000000);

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
    ('Nissan');

INSERT INTO car_models (brand_id, type_id, name)
SELECT b.brand_id, t.type_id, source.model_name
FROM (
    VALUES
        ('Toyota', 'Внедорожник', 'Land Cruiser'),
        ('Toyota', 'Представительский', 'Century'),
        ('Toyota', 'Седан', 'Camry'),
        ('Toyota', 'Хэтчбек', 'Corolla Hatchback'),
        ('BMW', 'Внедорожник', 'X5'),
        ('BMW', 'Представительский', '7 Series'),
        ('BMW', 'Спортивный', 'M4'),
        ('BMW', 'Седан', '3 Series'),
        ('Mercedes-Benz', 'Внедорожник', 'G-Class'),
        ('Mercedes-Benz', 'Представительский', 'S-Class'),
        ('Mercedes-Benz', 'Спортивный', 'AMG GT'),
        ('Mercedes-Benz', 'Седан', 'E-Class'),
        ('Audi', 'Внедорожник', 'Q7'),
        ('Audi', 'Представительский', 'A8'),
        ('Audi', 'Седан', 'A6'),
        ('Audi', 'Спортивный', 'RS5'),
        ('Lada', 'Внедорожник', 'Niva Travel'),
        ('Lada', 'Седан', 'Vesta'),
        ('Lada', 'Седан', 'Granta'),
        ('Lada', 'Универсал', 'Largus'),
        ('Kia', 'Внедорожник', 'Sportage'),
        ('Kia', 'Представительский', 'K9'),
        ('Kia', 'Седан', 'Rio'),
        ('Kia', 'Хэтчбек', 'Ceed'),
        ('Hyundai', 'Внедорожник', 'Palisade'),
        ('Hyundai', 'Представительский', 'Grandeur'),
        ('Hyundai', 'Седан', 'Solaris'),
        ('Hyundai', 'Хэтчбек', 'i30'),
        ('Porsche', 'Внедорожник', 'Cayenne'),
        ('Porsche', 'Представительский', 'Panamera'),
        ('Porsche', 'Спортивный', '911'),
        ('Porsche', 'Спортивный', 'Taycan'),
        ('Renault', 'Внедорожник', 'Duster'),
        ('Renault', 'Седан', 'Logan'),
        ('Renault', 'Хэтчбек', 'Sandero'),
        ('Renault', 'Мини', 'Twingo'),
        ('Ford', 'Внедорожник', 'Explorer'),
        ('Ford', 'Седан', 'Mondeo'),
        ('Ford', 'Хэтчбек', 'Focus'),
        ('Ford', 'Спортивный', 'Mustang'),
        ('Volkswagen', 'Внедорожник', 'Touareg'),
        ('Volkswagen', 'Представительский', 'Phaeton'),
        ('Volkswagen', 'Хэтчбек', 'Golf'),
        ('Volkswagen', 'Универсал', 'Passat Variant'),
        ('Nissan', 'Внедорожник', 'Patrol'),
        ('Nissan', 'Представительский', 'Teana'),
        ('Nissan', 'Хэтчбек', 'Qashqai'),
        ('Nissan', 'Спортивный', 'Z')
) AS source(brand_name, type_name, model_name)
JOIN brands b ON b.name = source.brand_name
JOIN car_types t ON t.name = source.type_name;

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
    'Generation ' || version_year,
    version_year,
    (120 + (m.model_id * 17 + version_year) % 481)::smallint,
    CASE
        WHEN m.model_id % 10 = 0 THEN NULL
        ELSE (1.4 + ((m.model_id + version_year) % 30) / 10.0)::numeric(3, 1)
    END,
    CASE
        WHEN m.model_id % 10 = 0 THEN 'electric'
        WHEN m.model_id % 7 = 0 THEN 'hybrid'
        WHEN m.model_id % 3 = 0 THEN 'diesel'
        ELSE 'petrol'
    END::car_market.fuel_type,
    CASE
        WHEN m.model_id % 5 = 0 THEN 'robotic'
        WHEN m.model_id % 4 = 0 THEN 'manual'
        ELSE 'automatic'
    END::car_market.transmission_type,
    CASE
        WHEN t.name = 'Внедорожник' OR m.model_id % 6 = 0 THEN 'all_wheel'
        WHEN m.model_id % 4 = 0 THEN 'rear'
        ELSE 'front'
    END::car_market.drive_type,
    round(
        t.min_price
        + (t.max_price - t.min_price) * ((m.model_id % 5) + 1) / 7
        + (version_year - 2021) * 120000,
        2
    )
FROM car_models m
JOIN car_types t ON t.type_id = m.type_id
CROSS JOIN (VALUES (2021::smallint), (2024::smallint)) AS years(version_year);

INSERT INTO colors (name)
VALUES
    ('Чёрный'),
    ('Белый'),
    ('Серебристый'),
    ('Серый'),
    ('Красный'),
    ('Синий'),
    ('Зелёный'),
    ('Бежевый');

INSERT INTO trims (name, description)
VALUES
    ('Base', 'Базовая комплектация для выбранного класса автомобиля'),
    ('Comfort', 'Дополнительный комфорт, мультимедиа и системы помощи водителю'),
    ('Luxury', 'Премиальная отделка и максимальный набор оборудования');

INSERT INTO version_colors (version_id, color_id, price_modifier)
SELECT
    v.version_id,
    c.color_id,
    CASE c.name
        WHEN 'Белый' THEN 0
        WHEN 'Чёрный' THEN 30000
        WHEN 'Серебристый' THEN 45000
        WHEN 'Серый' THEN 40000
        WHEN 'Красный' THEN 70000
        WHEN 'Синий' THEN 65000
        WHEN 'Зелёный' THEN 80000
        WHEN 'Бежевый' THEN 55000
    END
FROM model_versions v
CROSS JOIN colors c;

INSERT INTO version_trims (version_id, trim_id, price_modifier)
SELECT
    v.version_id,
    t.trim_id,
    CASE t.name
        WHEN 'Base' THEN 0
        WHEN 'Comfort' THEN 350000
        WHEN 'Luxury' THEN 900000
    END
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
    ('Воронеж Авто', 'Воронеж', 'Московский проспект, 116', 4.4);

INSERT INTO dealership_brands (dealership_id, brand_id)
SELECT
    d.dealership_id,
    ((d.dealership_id + offsets.offset_value - 1) % 12) + 1
FROM dealerships d
CROSS JOIN generate_series(0, 3) AS offsets(offset_value);
