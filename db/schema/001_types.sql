\set ON_ERROR_STOP on

CREATE SCHEMA IF NOT EXISTS car_market;

CREATE TYPE car_market.fuel_type AS ENUM (
    'petrol',
    'diesel',
    'hybrid',
    'electric'
);

CREATE TYPE car_market.transmission_type AS ENUM (
    'manual',
    'automatic',
    'robotic'
);

CREATE TYPE car_market.drive_type AS ENUM (
    'front',
    'rear',
    'all_wheel'
);

CREATE TYPE car_market.listing_status AS ENUM (
    'active',
    'reserved',
    'sold',
    'removed'
);

CREATE TYPE car_market.sale_type AS ENUM (
    'new',
    'used'
);
