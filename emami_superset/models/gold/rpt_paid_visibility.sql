{{ config(
    materialized='table',
    engine='MergeTree()',
    partition_by='toYYYYMM(visit_date)',
    order_by='(visit_date, store_id, visibility_definition_id, mid, vid)',
    settings={'allow_nullable_key': 1}
) }}

-- Superset-ready report table. The fact already carries date, store,
-- employee, definition, presence, reason, value-name, and image fields.
SELECT *
FROM {{ ref('fct_paid_visibility') }}
