{{ config(materialized='table') }}

SELECT

    p.emp_id,

    p.store_id,

    p.visit_date,

    p.planned_visit,

    if(a.covered_flag = 'Y', 1, 0) AS covered_visit,

    if(a.executed_flag = 'Y', 1, 0) AS executed_visit,

    a.market_minutes,

    a.store_minutes,

    a.nonworking_reason_id,

    a.coverage_reason_id,

    a.execution_reason_id

FROM {{ ref('int_planned_visits') }} p

LEFT JOIN {{ ref('int_actual_visits') }} a
    ON p.emp_id = a.emp_id
    AND p.store_id = a.store_id
    AND p.visit_date = a.visit_date