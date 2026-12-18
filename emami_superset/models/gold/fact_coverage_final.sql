{{ config(
    materialized='view',
    unique_key='coverage_sk'
) }}

SELECT
    cityHash64(
        p.emp_id,
        p.store_id,
        p.visit_date
    ) AS coverage_sk,

    d.date_key AS date_key,

    p.emp_id AS emp_id,
    p.store_id AS store_id,

    p.planned_visit AS planned_visit,

    c.covered_visit AS covered_visit,
    c.executed_visit AS executed_visit,

    c.market_minutes AS market_minutes,
    c.store_minutes AS store_minutes,


    c.coverage_reason_id AS coverage_reason_id,
    c.execution_reason_id AS execution_reason_id

FROM {{ ref('int_planned_visits') }} AS p

LEFT JOIN {{ ref('int_coverage') }} AS c
    ON  c.emp_id = p.emp_id
    AND c.store_id = p.store_id
    AND c.visit_date = p.visit_date

INNER JOIN {{ ref('dim_date') }} AS d
    ON d.full_date = p.visit_date

WHERE p.planned_visit = 1
  AND p.visit_date >= toDate('2026-01-01')
  AND p.visit_date <= today()
