{{ config(
    materialized='table',
    engine='MergeTree()',
    partition_by='toYYYYMM(visit_date)',
    order_by='(visit_date, store_id, sos_definition_id)'
) }}

WITH sos_instance AS (
    SELECT
        store_id,
        visit_date,
        sos_definition_id,
        sos_id,
        any(header_item_key) AS header_item_key,
        sum(ifNull(child_self_facing, 0)) AS product_facing,
        -- The header facing is the category shelf total and repeats on child rows.
        max(header_facing) AS shelf_facing,
        nullIf(max(sos_target), 0) AS target_sos,
        any(sos_target_from_date) AS sos_target_from_date,
        any(sos_target_to_date) AS sos_target_to_date
    FROM {{ ref('fct_sos_child') }}
    GROUP BY store_id, visit_date, sos_definition_id, sos_id
),

store_visit_sos AS (
    SELECT
        store_id,
        visit_date,
        sos_definition_id,
        any(header_item_key) AS header_item_key,
        sum(product_facing) AS product_facing,
        sum(shelf_facing) AS shelf_facing,
        nullIf(max(target_sos), 0) AS target_sos,
        min(sos_target_from_date) AS sos_target_from_date,
        max(sos_target_to_date) AS sos_target_to_date
    FROM sos_instance
    GROUP BY store_id, visit_date, sos_definition_id
),

measures AS (
    SELECT
        store_id,
        visit_date,
        sos_definition_id,
        header_item_key,
        product_facing,
        shelf_facing,
        target_sos,
        sos_target_from_date,
        sos_target_to_date,
        round(100.0 * product_facing / nullIf(shelf_facing, 0), 2) AS actual_sos,
        if(ifNull(shelf_facing, 0) > 0 AND isNotNull(target_sos), 1, 0) AS sos_has_target,
        if(ifNull(shelf_facing, 0) > 0, 1, 0) AS sos_has_shelf_facing,
        if(
            ifNull(shelf_facing, 0) <= 0 OR isNull(target_sos),
            CAST(NULL, 'Nullable(UInt8)'),
            toUInt8(
                divideDecimal(
                    toDecimal256(product_facing, 8),
                    toDecimal256(greatest(ifNull(shelf_facing, 0), 1), 8),
                    8
                ) * 100 > target_sos
            )
        ) AS achieved_sos
    FROM store_visit_sos
)

SELECT
    m.store_id AS store_id,
    m.visit_date AS visit_date,
    toStartOfMonth(m.visit_date) AS visit_month,
    formatDateTime(m.visit_date, '%Y-%m') AS month_label,
    d.full_date AS calendar_date,
    d.year AS calendar_year,
    d.quarter AS calendar_quarter,
    d.month AS calendar_month,
    d.month_name AS calendar_month_name,
    m.sos_definition_id AS sos_definition_id,
    def.sos_definition_name AS sos_definition_name,
    hi.item_type AS header_type,
    hi.item_name AS header_name,
    s.store_name AS store_name,
    s.city_name AS city_name,
    s.state_name AS state_name,
    s.region_name AS region_name,
    s.channel_name AS channel_name,
    s.chain_name AS chain_name,
    s.store_type AS store_type,
    m.sos_target_from_date AS sos_target_from_date,
    m.sos_target_to_date AS sos_target_to_date,
    m.shelf_facing AS shelf_facing,
    m.product_facing AS product_facing,
    m.actual_sos AS actual_sos,
    m.target_sos AS target_sos,
    if(
        isNull(m.actual_sos) OR isNull(m.target_sos),
        CAST(NULL, 'Nullable(Float64)'),
        round(m.actual_sos - m.target_sos, 2)
    ) AS difference_sos,
    m.sos_has_target AS sos_has_target,
    m.sos_has_shelf_facing AS sos_has_shelf_facing,
    m.achieved_sos AS achieved_sos
FROM measures AS m
LEFT JOIN {{ ref('dim_date') }} AS d
       ON d.date_key = toYYYYMMDD(m.visit_date)
LEFT JOIN {{ ref('dim_sos_definition') }} AS def
       ON def.sos_definition_id = m.sos_definition_id
LEFT JOIN {{ ref('dim_sos_item') }} AS hi
       ON hi.sos_item_key = m.header_item_key
LEFT JOIN {{ ref('dim_store') }} AS s
       ON s.store_id = m.store_id
