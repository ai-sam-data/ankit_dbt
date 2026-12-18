{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='reason_id'
) }}

SELECT

    coalesce(mnr.ReasonId, 0) AS reason_id,
    coalesce(mnr.Reason, '') AS reason_remarks

FROM {{ source('bronze', 'Master_NonWorkingReason') }} AS mnr