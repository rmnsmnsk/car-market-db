\set ON_ERROR_STOP on

SET search_path TO car_market, public;

CREATE TABLE brands (
    brand_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(100) NOT NULL UNIQUE,
    CONSTRAINT brands_name_not_blank CHECK (btrim(name) <> '')
);

CREATE TABLE car_types (
    type_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(100) NOT NULL UNIQUE,
    base_equipment text NOT NULL,
    min_price numeric(14, 2) NOT NULL,
    max_price numeric(14, 2) NOT NULL,
    CONSTRAINT car_types_name_not_blank CHECK (btrim(name) <> ''),
    CONSTRAINT car_types_base_equipment_not_blank CHECK (btrim(base_equipment) <> ''),
    CONSTRAINT car_types_price_range_positive CHECK (min_price > 0 AND max_price > 0),
    CONSTRAINT car_types_price_range_valid CHECK (min_price <= max_price)
);

CREATE TABLE car_models (
    model_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    brand_id bigint NOT NULL REFERENCES brands (brand_id) ON DELETE RESTRICT,
    type_id bigint NOT NULL REFERENCES car_types (type_id) ON DELETE RESTRICT,
    name varchar(100) NOT NULL,
    CONSTRAINT car_models_name_not_blank CHECK (btrim(name) <> ''),
    CONSTRAINT car_models_brand_name_unique UNIQUE (brand_id, name)
);

CREATE TABLE model_versions (
    version_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    model_id bigint NOT NULL REFERENCES car_models (model_id) ON DELETE CASCADE,
    version_name varchar(120) NOT NULL,
    release_year smallint NOT NULL,
    horsepower smallint NOT NULL,
    engine_volume numeric(3, 1),
    fuel_type car_market.fuel_type NOT NULL,
    transmission_type car_market.transmission_type NOT NULL,
    drive_type car_market.drive_type NOT NULL,
    base_price numeric(14, 2) NOT NULL,
    CONSTRAINT model_versions_name_not_blank CHECK (btrim(version_name) <> ''),
    CONSTRAINT model_versions_year_valid CHECK (release_year BETWEEN 1886 AND 2100),
    CONSTRAINT model_versions_horsepower_positive CHECK (horsepower > 0),
    CONSTRAINT model_versions_engine_volume_valid CHECK (
        (fuel_type = 'electric' AND engine_volume IS NULL)
        OR
        (fuel_type <> 'electric' AND engine_volume > 0)
    ),
    CONSTRAINT model_versions_price_positive CHECK (base_price > 0),
    CONSTRAINT model_versions_unique UNIQUE (model_id, version_name, release_year)
);

CREATE TABLE colors (
    color_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(80) NOT NULL UNIQUE,
    CONSTRAINT colors_name_not_blank CHECK (btrim(name) <> '')
);

CREATE TABLE trims (
    trim_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(100) NOT NULL UNIQUE,
    description text NOT NULL,
    CONSTRAINT trims_name_not_blank CHECK (btrim(name) <> ''),
    CONSTRAINT trims_description_not_blank CHECK (btrim(description) <> '')
);

CREATE TABLE version_colors (
    version_id bigint NOT NULL REFERENCES model_versions (version_id) ON DELETE CASCADE,
    color_id bigint NOT NULL REFERENCES colors (color_id) ON DELETE RESTRICT,
    price_modifier numeric(14, 2) NOT NULL DEFAULT 0,
    PRIMARY KEY (version_id, color_id),
    CONSTRAINT version_colors_modifier_nonnegative CHECK (price_modifier >= 0)
);

CREATE TABLE version_trims (
    version_id bigint NOT NULL REFERENCES model_versions (version_id) ON DELETE CASCADE,
    trim_id bigint NOT NULL REFERENCES trims (trim_id) ON DELETE RESTRICT,
    price_modifier numeric(14, 2) NOT NULL DEFAULT 0,
    PRIMARY KEY (version_id, trim_id),
    CONSTRAINT version_trims_modifier_nonnegative CHECK (price_modifier >= 0)
);

CREATE TABLE dealerships (
    dealership_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(150) NOT NULL,
    city varchar(100) NOT NULL,
    address varchar(250) NOT NULL,
    rating numeric(2, 1) NOT NULL,
    CONSTRAINT dealerships_name_not_blank CHECK (btrim(name) <> ''),
    CONSTRAINT dealerships_city_not_blank CHECK (btrim(city) <> ''),
    CONSTRAINT dealerships_address_not_blank CHECK (btrim(address) <> ''),
    CONSTRAINT dealerships_rating_valid CHECK (rating BETWEEN 0 AND 5),
    CONSTRAINT dealerships_address_unique UNIQUE (city, address)
);

CREATE TABLE dealership_brands (
    dealership_id bigint NOT NULL REFERENCES dealerships (dealership_id) ON DELETE CASCADE,
    brand_id bigint NOT NULL REFERENCES brands (brand_id) ON DELETE CASCADE,
    PRIMARY KEY (dealership_id, brand_id)
);

CREATE TABLE new_car_offers (
    offer_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    dealership_id bigint NOT NULL REFERENCES dealerships (dealership_id) ON DELETE RESTRICT,
    version_id bigint NOT NULL,
    trim_id bigint NOT NULL,
    color_id bigint NOT NULL,
    final_price numeric(14, 2) NOT NULL,
    listed_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status car_market.listing_status NOT NULL DEFAULT 'active',
    CONSTRAINT new_car_offers_price_positive CHECK (final_price > 0),
    CONSTRAINT new_car_offers_version_trim_fk
        FOREIGN KEY (version_id, trim_id)
        REFERENCES version_trims (version_id, trim_id)
        ON DELETE RESTRICT,
    CONSTRAINT new_car_offers_version_color_fk
        FOREIGN KEY (version_id, color_id)
        REFERENCES version_colors (version_id, color_id)
        ON DELETE RESTRICT
);

CREATE TABLE used_cars (
    used_car_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    dealership_id bigint NOT NULL REFERENCES dealerships (dealership_id) ON DELETE RESTRICT,
    version_id bigint NOT NULL,
    trim_id bigint NOT NULL,
    color_id bigint NOT NULL,
    manufacture_year smallint NOT NULL,
    current_price numeric(14, 2) NOT NULL,
    mileage integer NOT NULL,
    owner_count smallint NOT NULL,
    condition_rating smallint NOT NULL,
    listed_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status car_market.listing_status NOT NULL DEFAULT 'active',
    CONSTRAINT used_cars_year_valid CHECK (manufacture_year BETWEEN 1886 AND 2100),
    CONSTRAINT used_cars_price_positive CHECK (current_price > 0),
    CONSTRAINT used_cars_mileage_nonnegative CHECK (mileage >= 0),
    CONSTRAINT used_cars_owner_count_nonnegative CHECK (owner_count >= 0),
    CONSTRAINT used_cars_condition_valid CHECK (condition_rating BETWEEN 1 AND 10),
    CONSTRAINT used_cars_version_trim_fk
        FOREIGN KEY (version_id, trim_id)
        REFERENCES version_trims (version_id, trim_id)
        ON DELETE RESTRICT,
    CONSTRAINT used_cars_version_color_fk
        FOREIGN KEY (version_id, color_id)
        REFERENCES version_colors (version_id, color_id)
        ON DELETE RESTRICT
);

CREATE TABLE used_price_history (
    price_history_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    used_car_id bigint NOT NULL REFERENCES used_cars (used_car_id) ON DELETE CASCADE,
    changed_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    price numeric(14, 2) NOT NULL,
    reason text NOT NULL,
    CONSTRAINT used_price_history_price_positive CHECK (price > 0),
    CONSTRAINT used_price_history_reason_not_blank CHECK (btrim(reason) <> '')
);

CREATE TABLE buyers (
    buyer_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name varchar(150) NOT NULL,
    phone varchar(30) NOT NULL UNIQUE,
    CONSTRAINT buyers_name_not_blank CHECK (btrim(name) <> ''),
    CONSTRAINT buyers_phone_not_blank CHECK (btrim(phone) <> '')
);

CREATE TABLE sales (
    sale_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    buyer_id bigint NOT NULL REFERENCES buyers (buyer_id) ON DELETE RESTRICT,
    new_offer_id bigint UNIQUE REFERENCES new_car_offers (offer_id) ON DELETE RESTRICT,
    used_car_id bigint UNIQUE REFERENCES used_cars (used_car_id) ON DELETE RESTRICT,
    sale_type car_market.sale_type NOT NULL,
    sold_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    sale_price numeric(14, 2) NOT NULL,
    CONSTRAINT sales_price_positive CHECK (sale_price > 0),
    CONSTRAINT sales_exactly_one_vehicle CHECK (num_nonnulls(new_offer_id, used_car_id) = 1),
    CONSTRAINT sales_type_matches_vehicle CHECK (
        (sale_type = 'new' AND new_offer_id IS NOT NULL AND used_car_id IS NULL)
        OR
        (sale_type = 'used' AND used_car_id IS NOT NULL AND new_offer_id IS NULL)
    )
);
