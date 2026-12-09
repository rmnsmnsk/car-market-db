\set ON_ERROR_STOP on

BEGIN;

\ir schema/001_types.sql
\ir schema/002_tables.sql
\ir schema/003_indexes.sql

\ir seed/001_reference_data.sql
\ir seed/002_demo_data.sql

\ir views/001_class_price_extremes.sql
\ir views/002_price_depreciation.sql
\ir views/003_used_alternatives.sql

\ir routines/001_sale_validation_function.sql
\ir routines/002_sale_validation_procedure.sql
\ir routines/003_sale_validation_trigger.sql
\ir routines/004_adjust_stale_prices.sql
\ir routines/005_new_version_discount_trigger.sql

COMMIT;
