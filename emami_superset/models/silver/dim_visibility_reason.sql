{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='visibility_reason_id'
) }}

SELECT
    toInt64(VisibilityReasonId) AS visibility_reason_id,
    VisibilityReason AS visibility_reason
FROM {{ source('bronze', 'Master_VisibilityReason') }}
