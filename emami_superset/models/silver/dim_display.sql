{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='display_id'
) }}

SELECT
    DisplayId AS display_id,
    DisplayCode AS display_code,
    DisplayName AS display_name,
    Paid AS is_paid_visibility,
    Additional AS is_additional_visibility,
    Competitor AS is_competitor_display
FROM {{ source('additional_visibility', 'Master_Display') }}
