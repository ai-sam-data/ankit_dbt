{{ config(
    materialized='table',
    engine='MergeTree()',
    partition_by='toYYYYMM(visit_date)',
    order_by='(visit_date, store_id, menu_id, visibility_definition_id, mid, vid)',
    settings={'allow_nullable_key': 1}
) }}

SELECT
    p.vid AS vid,
    p.mid AS mid,
    p.date_key AS date_key,
    p.visit_date AS visit_date,
    toStartOfMonth(p.visit_date) AS visit_month,
    formatDateTime(p.visit_date, '%Y-%m') AS month_label,
    p.store_id AS store_id,
    s.store_name AS store_name,
    s.city_name AS city_name,
    s.state_name AS state_name,
    s.region_name AS region_name,
    s.channel_name AS channel_name,
    s.chain_name AS chain_name,
    p.emp_id AS emp_id,
    e.emp_name AS employee_name,
    e.supervisor_id AS supervisor_id,
    e.supervisor_name AS supervisor_name,
    p.menu_id AS menu_id,
    vd.menu_name AS menu_name,
    p.visibility_id AS visibility_id,
    v.VisibilityName AS visibility_name,
    p.visibility_definition_id AS visibility_definition_id,
    vd.visibility_definition_name AS visibility_definition_name,
    CASE p.visibility_table
        WHEN 'Master_Category' THEN 'Category'
        WHEN 'Master_SubCategory' THEN 'SubCategory'
        WHEN 'Master_Brand' THEN 'Brand'
        WHEN 'Master_SubBrand' THEN 'SubBrand'
        ELSE p.visibility_table
    END AS visibility_details,
    p.visibility_value_id AS visibility_details_id,
    vv.value_name AS visibility_value_name,
    p.present AS present,
    p.present_flag AS present_flag,
    p.reason_id AS reason_id,
    if(
        isNull(p.reason_id),
        CAST(NULL, 'Nullable(String)'),
        toNullable(r.visibility_reason)
    ) AS reason,
    if(
        p.present_flag = 1 AND notEmpty(ifNull(p.image_file_1, '')),
        concat('{{ var("paid_visibility_base_url") }}', ifNull(p.image_file_1, '')),
        ''
    ) AS image_url_1,
    if(
        p.present_flag = 1 AND notEmpty(ifNull(p.image_file_2, '')),
        concat('{{ var("paid_visibility_base_url") }}', ifNull(p.image_file_2, '')),
        ''
    ) AS image_url_2
FROM {{ ref('int_paid_visibility') }} AS p
LEFT JOIN {{ ref('dim_visibility_definition') }} AS vd
    ON p.visibility_definition_id = vd.visibility_definition_id
   AND p.menu_id = vd.menu_id
LEFT JOIN {{ source('bronze', 'Master_Visibility') }} AS v
    ON p.visibility_id = v.VisibilityId
LEFT JOIN {{ ref('int_visibility_value') }} AS vv
    ON p.visibility_table = vv.table_name
   AND p.visibility_value_id = vv.value_id
LEFT JOIN {{ ref('dim_visibility_reason') }} AS r
    ON p.reason_id = r.visibility_reason_id
LEFT JOIN {{ ref('dim_store') }} AS s
    ON p.store_id = s.store_id
LEFT JOIN {{ ref('dim_employee') }} AS e
    ON p.emp_id = e.emp_id
WHERE p.visit_date >= toDate('2026-01-01')
  AND p.visit_date <= today()
