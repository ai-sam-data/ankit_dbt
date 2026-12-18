{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='journey_id',
    settings={'allow_nullable_key': 1}
) }}

SELECT

    Id AS journey_id,

    StoreId AS store_id,

    EmpId AS emp_id,

    toDate(VisitDate) AS visit_date,

    CASE
        WHEN Deviation = false THEN 1
        ELSE 0
    END AS planned_visit,

    Deviation,

    Holiday

FROM {{ source('bronze', 'Mapping_JourneyPlan') }}
WHERE toDate(VisitDate) >= toDate('2026-01-01')
  AND toDate(VisitDate) <= today()
