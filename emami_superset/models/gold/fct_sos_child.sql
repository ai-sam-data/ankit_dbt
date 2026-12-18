{{ config(
    materialized='table',
    engine='MergeTree()',
    partition_by='toYYYYMM(visit_date)',
    order_by='(store_id, visit_date, mid, sos_child_id)'
) }}

SELECT
    -- Keys / grain
    sos_child_id,
    sos_id,
    mid,

    -- Dimension keys
    toYYYYMMDD(visit_date) AS date_key,
    visit_date,
    store_id,
    emp_id,
    sos_definition_id,
    sos_target_from_date,
    sos_target_to_date,
    cityHash64(ifNull(header_item_type, ''), ifNull(toString(header_item_id), '')) AS header_item_key,
    cityHash64(ifNull(child_item_type, ''), ifNull(toString(child_item_id), '')) AS child_item_key,

    -- Measures
    header_facing,          -- NON-ADDITIVE: repeats on every child row of the same sos_id
    child_total_facing,
    child_self_facing,
    sos_target,             -- a level, not a quantity: MAX, never SUM

    -- Audit
    now() AS update_date

FROM {{ ref('int_sos_lines') }}
