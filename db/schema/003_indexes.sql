\set ON_ERROR_STOP on

SET search_path TO car_market, public;

CREATE INDEX idx_car_models_brand_type
    ON car_models (brand_id, type_id);

CREATE INDEX idx_car_models_type
    ON car_models (type_id);

CREATE INDEX idx_model_versions_model
    ON model_versions (model_id, release_year DESC);

CREATE INDEX idx_version_colors_color
    ON version_colors (color_id);

CREATE INDEX idx_version_trims_trim
    ON version_trims (trim_id);

CREATE INDEX idx_dealership_brands_brand
    ON dealership_brands (brand_id, dealership_id);

CREATE INDEX idx_new_car_offers_dealership_status
    ON new_car_offers (dealership_id, status);

CREATE INDEX idx_new_car_offers_version
    ON new_car_offers (version_id);

CREATE INDEX idx_new_car_offers_active_price
    ON new_car_offers (final_price)
    WHERE status = 'active';

CREATE INDEX idx_used_cars_dealership_status
    ON used_cars (dealership_id, status);

CREATE INDEX idx_used_cars_version_price
    ON used_cars (version_id, current_price);

CREATE INDEX idx_used_cars_active_listed_at
    ON used_cars (listed_at)
    WHERE status = 'active';

CREATE INDEX idx_used_cars_active_price
    ON used_cars (current_price)
    WHERE status = 'active';

CREATE INDEX idx_used_price_history_car_date
    ON used_price_history (used_car_id, changed_at DESC);

CREATE INDEX idx_sales_buyer_date
    ON sales (buyer_id, sold_at DESC);

CREATE INDEX idx_sales_sold_at
    ON sales (sold_at DESC);
