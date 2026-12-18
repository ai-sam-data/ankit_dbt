{{ config(
    materialized='table',
    engine='MergeTree()',
    partition_by='toYYYYMM(visit_date)',
    order_by='(visit_date, region_id, state_id, city_id, store_id, additional_visibility_id)',
    settings={'allow_nullable_key': 1}
) }}

-- One row per distinct source Additional Visibility ID, ready for Superset.
-- Keep KPI aggregation as saved metrics so filters use the selected rows.
SELECT *
FROM {{ ref('fct_additional_visibility') }}
