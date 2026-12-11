\set ON_ERROR_STOP on

BEGIN;

SET search_path TO car_market, public;

\echo '1. Проверка запросов 1-4'
\o /dev/null
\ir ../db/queries/001_brands_by_classes.sql
\ir ../db/queries/002_used_price_loss.sql
\ir ../db/queries/003_multibrand_dealerships.sql
\ir ../db/queries/004_used_price_spread.sql
\o

CREATE TEMP TABLE alternative_check ON COMMIT DROP AS
SELECT
    row_number() OVER () AS output_order,
    alternatives.*
FROM find_used_alternatives(23) AS alternatives;

DO $$
DECLARE
    v_count integer;
    v_first numeric;
    v_last numeric;
BEGIN
    -- Запрос 1: марки с внедорожниками и представительскими моделями
    SELECT count(*) INTO v_count
    FROM (
        SELECT b.brand_id
        FROM brands b
        JOIN car_models cm ON cm.brand_id = b.brand_id
        JOIN car_types ct ON ct.type_id = cm.type_id
        GROUP BY b.brand_id
        HAVING count(*) FILTER (WHERE ct.name = 'Внедорожник') > 0
           AND count(*) FILTER (WHERE ct.name = 'Представительский') > 0
    ) matching_brands;

    IF v_count <> 9 THEN
        RAISE EXCEPTION 'Запрос 1: ожидалось 9 марок, найдено %', v_count;
    END IF;

    -- Запрос 2: потеря более 20%
    SELECT count(*) INTO v_count
    FROM used_cars uc
    JOIN model_versions mv ON mv.version_id = uc.version_id
    WHERE ROUND((mv.base_price - uc.current_price) / mv.base_price * 100, 2) > 20;

    IF v_count = 0 THEN
        RAISE EXCEPTION 'Запрос 2 не вернул ни одного автомобиля';
    END IF;

    -- Запрос 3: салоны с тремя и более марками
    SELECT count(*) INTO v_count
    FROM (
        SELECT dealership_id
        FROM dealership_brands
        GROUP BY dealership_id
        HAVING count(DISTINCT brand_id) >= 3
    ) multibrand_dealerships;

    IF v_count <> 12 THEN
        RAISE EXCEPTION 'Запрос 3: ожидалось 12 салонов, найдено %', v_count;
    END IF;

    -- Запрос 4: разница максимальной и минимальной цены минимум в 2 раза
    SELECT count(*) INTO v_count
    FROM (
        SELECT cm.model_id
        FROM used_cars uc
        JOIN model_versions mv ON mv.version_id = uc.version_id
        JOIN car_models cm ON cm.model_id = mv.model_id
        GROUP BY cm.model_id
        HAVING max(uc.current_price) >= 2 * min(uc.current_price)
    ) spread_models;

    IF v_count = 0 THEN
        RAISE EXCEPTION 'Запрос 4 не вернул ни одной модели';
    END IF;

    -- Представление 1: самая дорогая и самая дешёвая машина по классам
    SELECT count(*) INTO v_count FROM v_class_price_extremes;
    IF v_count <> 7 THEN
        RAISE EXCEPTION 'Представление 1: ожидалось 7 классов, найдено %', v_count;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM v_class_price_extremes
        WHERE cheapest_price > most_expensive_price
           OR cheapest_brand IS NULL
           OR cheapest_model IS NULL
           OR most_expensive_brand IS NULL
           OR most_expensive_model IS NULL
    ) THEN
        RAISE EXCEPTION 'Представление 1 содержит некорректные данные';
    END IF;

    -- Представление 2: динамика падения цен
    SELECT count(*) INTO v_count FROM price_drop_dynamics_view;
    IF v_count = 0 THEN
        RAISE EXCEPTION 'Представление 2 не вернуло ни одной модели';
    END IF;

    SELECT "Потеря цены в год (%)" INTO v_first
    FROM price_drop_dynamics_view
    LIMIT 1;

    SELECT "Потеря цены в год (%)" INTO v_last
    FROM price_drop_dynamics_view
    ORDER BY "Потеря цены в год (%)" ASC
    LIMIT 1;

    IF v_first < v_last THEN
        RAISE EXCEPTION 'Представление 2 отсортировано не по убыванию потери цены';
    END IF;

    -- Функция и представление 3: б/у альтернативы
    SELECT count(*) INTO v_count FROM alternative_check;
    IF v_count = 0 OR v_count > 10 THEN
        RAISE EXCEPTION 'Подбор альтернатив вернул % строк (ожидалось от 1 до 10)', v_count;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM alternative_check
        WHERE mileage > 100000
           OR manufacture_year < EXTRACT(YEAR FROM CURRENT_DATE) - 5
    ) THEN
        RAISE EXCEPTION 'Среди альтернатив есть автомобиль старше 5 лет или с пробегом более 100 000 км';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM alternative_check current_row
        JOIN alternative_check next_row
          ON next_row.output_order = current_row.output_order + 1
        WHERE next_row.price_difference < current_row.price_difference
    ) THEN
        RAISE EXCEPTION 'Альтернативы не отсортированы по близости цены';
    END IF;

    IF (SELECT count(*) FROM v_used_alternatives WHERE offer_id = 23)
       <> (SELECT count(*) FROM find_used_alternatives(23)) THEN
        RAISE EXCEPTION 'Представление 3 и функция find_used_alternatives возвращают разные данные';
    END IF;
END;
$$;

ROLLBACK;

\echo 'Все проверки запросов и представлений успешно пройдены.';
