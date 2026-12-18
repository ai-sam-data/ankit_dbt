{{ config(
    materialized='table',
    engine='MergeTree()',
    partition_by='toYYYYMM(visit_date)',
    order_by='(visit_date, store_id, emp_id, additional_visibility_id)',
    settings={'allow_nullable_key': 1}
) }}

SELECT
    i.project_id AS project_id,
    i.additional_visibility_id AS additional_visibility_id,
    i.mid AS mid,
    i.date_key AS date_key,
    i.visit_date AS visit_date,
    toStartOfMonth(i.visit_date) AS visit_month,
    formatDateTime(i.visit_date, '%Y-%m') AS month_label,
    i.store_id AS store_id,
    s.store_name AS store_name,
    s.store_type_id AS store_type_id,
    s.store_type AS store_type,
    s.channel_id AS channel_id,
    s.channel_name AS channel_name,
    s.chain_id AS chain_id,
    s.chain_name AS chain_name,
    s.region_id AS region_id,
    s.region_name AS region_name,
    s.state_id AS state_id,
    s.state_name AS state_name,
    s.city_id AS city_id,
    s.city_name AS city_name,
    i.emp_id AS emp_id,
    e.emp_name AS employee_name,
    e.supervisor_id AS supervisor_id,
    e.supervisor_name AS supervisor_name,
    i.brand_id AS brand_id,
    b.brand_name AS brand_name,
    b.brand_code AS brand_code,
    i.display_id AS display_id,
    d.display_name AS display_name,
    d.display_code AS display_code,
    i.remark AS remark,
    toUInt8(1) AS present_flag,
    toLowCardinality('Y') AS present,
    toUInt8(notEmpty(ifNull(i.image_file, ''))) AS has_image,
    if(
        notEmpty(ifNull(i.image_file, '')),
        concat('{{ var("additional_visibility_image_base_url") }}', ifNull(i.image_file, '')),
        ''
    ) AS image_url,
    i.created_at AS created_at,
    i.updated_at AS updated_at
FROM {{ ref('int_additional_visibility') }} AS i
LEFT JOIN {{ ref('dim_store') }} AS s
    ON i.store_id = s.store_id
LEFT JOIN {{ ref('dim_employee') }} AS e
    ON i.emp_id = e.emp_id
LEFT JOIN {{ ref('dim_brand') }} AS b
    ON i.brand_id = b.brand_id
LEFT JOIN {{ ref('dim_display') }} AS d
    ON i.display_id = d.display_id
WHERE e.emp_id IS NULL
   OR lowerUTF8(ifNull(e.emp_name, '')) NOT LIKE 'test%'
