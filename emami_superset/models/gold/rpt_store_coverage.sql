{{ config(
    materialized='table'
) }}

SELECT

    /* =========================================================
       FACT
       ========================================================= */

    cityHash64(
        fc.emp_id,
        fc.store_id,
        fc.date_key
    ) AS coverage_sk,

    fc.date_key AS date_key,
    fc.emp_id AS employee_id,
    fc.store_id AS store_id,

    fc.planned_visit AS planned_visit,
    fc.covered_visit AS covered_visit,
    fc.executed_visit AS executed_visit,

    fc.market_minutes AS market_minutes,
    fc.store_minutes AS store_minutes,

    fc.coverage_reason_id AS coverage_reason_id,
    fc.execution_reason_id AS execution_reason_id,


    /* =========================================================
       DATE DIMENSION
       ========================================================= */

    dd.full_date AS visit_date,
    toStartOfMonth(dd.full_date) AS visit_month,

    dd.year AS year,
    dd.quarter AS quarter,
    dd.month AS month,
    dd.month_name AS month_name,

    dd.week AS week,
    dd.day AS day,
    dd.day_of_week AS day_of_week,
    dd.day_name AS day_name,

    dd.is_weekend AS is_weekend,


    /* =========================================================
       EMPLOYEE DIMENSION
       ========================================================= */

    de.emp_code AS employee_code,
    de.emp_name AS employee_name,
    de.position_code AS position_code,
    de.gender AS gender,

    de.designation_id AS designation_id,
    de.designation_name AS designation,

    de.user_name AS username,

    de.ba_status AS employee_status,

    de.birth_date AS birth_date,
    de.join_date AS join_date,
    de.doj AS date_of_joining,
    de.resign_date AS resignation_date,


    /* =========================================================
       EMPLOYEE HIERARCHY
       ========================================================= */

    de.supervisor_id AS supervisor_id,
    de.supervisor_code AS supervisor_code,
    de.supervisor_name AS supervisor_name,

    de.manager_id AS manager_id,
    de.manager_code AS manager_code,
    de.manager_name AS manager_name,

    de.sr_manager_id AS senior_manager_id,
    de.sr_manager_code AS senior_manager_code,
    de.sr_manager_name AS senior_manager_name,


    /* =========================================================
       EMPLOYEE LOCATION
       ========================================================= */

    de.city_id AS employee_city_id,
    de.city_code AS employee_city_code,
    de.city_name AS employee_city,

    de.state_id AS employee_state_id,
    de.state_code AS employee_state_code,
    de.state_name AS employee_state,

    de.region_id AS employee_region_id,
    de.region_code AS employee_region_code,
    de.region_name AS employee_region,

    de.country_id AS employee_country_id,
    de.country_name AS employee_country,


    /* =========================================================
       EMPLOYEE RIGHT
       ========================================================= */

    de.right_id AS right_id,
    de.right_name AS right_name,


    /* =========================================================
       STORE DIMENSION
       ========================================================= */

    ds.store_code AS store_code,
    ds.store_unique_code AS store_unique_code,
    ds.store_name AS store_name,

    ds.address AS store_address,
    ds.pincode AS store_pincode,

    ds.active AS store_active,
    ds.area AS store_area,

    ds.latitude AS latitude,
    ds.longitude AS longitude,


    /* =========================================================
       STORE GEOGRAPHY
       ========================================================= */

    ds.city_id AS store_city_id,
    ds.city_code AS store_city_code,
    ds.city_name AS city,

    ds.state_id AS store_state_id,
    ds.state_code AS store_state_code,
    ds.state_name AS state,

    ds.region_id AS store_region_id,
    ds.region_code AS store_region_code,
    ds.region_name AS region,

    ds.country_id AS store_country_id,
    ds.country_code AS store_country_code,
    ds.country_name AS country,


    /* =========================================================
       CHANNEL
       ========================================================= */

    ds.channel_id AS channel_id,
    ds.channel_code AS channel_code,
    ds.channel_name AS channel,


    /* =========================================================
       CHAIN / KEY ACCOUNT
       ========================================================= */

    ds.chain_id AS chain_id,
    ds.chain_code AS chain_code,
    ds.chain_name AS key_account,


    /* =========================================================
       STORE CLASSIFICATION
       ========================================================= */

    ds.store_type_id AS store_type_id,
    ds.store_type_code AS store_type_code,
    ds.store_type AS store_type,

    ds.store_category_id AS store_category_id,
    ds.store_category AS store_category,

    ds.store_class_id AS store_class_id,
    ds.store_class AS store_class,


    /* =========================================================
       CUSTOMER / DISTRIBUTOR
       ========================================================= */

    ds.emami_cust_code AS customer_code,

    ds.distributor_id AS distributor_id,
    ds.distributor_code AS distributor_code,
    ds.distributor AS distributor_name,


    /* =========================================================
       ACCOUNT / TERRITORY
       ========================================================= */

    ds.account_layer AS account_layer,
    ds.territory AS territory,


    /* =========================================================
       SALES TERRITORY
       ========================================================= */

    ds.st_layer_one_id AS sales_territory_layer_one_id,
    ds.st_layer_one_name AS sales_territory_layer_one,

    ds.st_layer_two_id AS sales_territory_layer_two_id,
    ds.st_layer_two_name AS sales_territory_layer_two,

    ds.st_layer_three_id AS sales_territory_layer_three_id,
    ds.st_layer_three_name AS sales_territory_layer_three,

    ds.st_layer_four_id AS sales_territory_layer_four_id,
    ds.st_layer_four_name AS sales_territory_layer_four,


    /* =========================================================
       COVERAGE REASON
       ========================================================= */

    --fc.coverage_reason_id AS coverage_reason_id,
    cr.reason_remarks AS reason_remarks,


    /* =========================================================
       EXECUTION REASON
       ========================================================= */

    
   --fc.execution_reason_id AS execution_reason_id,
    er.reason_remarks AS execution_reason,


    /* =========================================================
       DERIVED METRICS
       ========================================================= */

    if(
        fc.planned_visit = 1
        AND fc.covered_visit = 1,
        1,
        0
    ) AS planned_and_covered,

    if(
        fc.planned_visit = 1
        AND fc.executed_visit = 1,
        1,
        0
    ) AS planned_and_executed,

    coalesce(fc.market_minutes, 0)
        + coalesce(fc.store_minutes, 0)
        AS total_minutes


/* =============================================================
   FACT
   ============================================================= */

FROM {{ ref('fact_coverage_final') }} AS fc


/* =============================================================
   DATE
   ============================================================= */

INNER JOIN {{ ref('dim_date') }} AS dd
    ON fc.date_key = dd.date_key


/* =============================================================
   EMPLOYEE
   ============================================================= */

INNER JOIN {{ ref('dim_employee') }} AS de
    ON fc.emp_id = de.emp_id


/* =============================================================
   STORE
   ============================================================= */

INNER JOIN {{ ref('dim_store') }} AS ds
    ON fc.store_id = ds.store_id


/* =============================================================
   COVERAGE REASON
   ============================================================= */

LEFT JOIN {{ ref('dim_nonworkingreason') }} AS cr
    ON fc.coverage_reason_id = cr.reason_id


/* =============================================================
   EXECUTION REASON
   ============================================================= */

LEFT JOIN {{ ref('dim_nonworkingreason') }} AS er
    ON fc.execution_reason_id = er.reason_id


WHERE lowerUTF8(de.emp_name) NOT LIKE 'test%'
  AND dd.full_date >= toDate('2026-01-01')
  AND dd.full_date <= today()
