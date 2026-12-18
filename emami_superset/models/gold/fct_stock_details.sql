{{ config(
    materialized='table',
    engine='MergeTree()',
    partition_by='toYYYYMM(visit_date)',
    order_by='(visit_date, store_id, emp_id, product_id, mid)',
    settings={'allow_nullable_key': 1}
) }}

SELECT
    p.product_id AS product_id,
    st.mid AS mid,
    st.store_id AS store_id,
    ds.store_name AS store_name,
    ds.city_name AS city_name,
    ds.state_name AS state_name,
    ds.region_name AS region_name,
    st.emp_id AS emp_id,
    e.emp_name AS employee_name,
    e.supervisor_id AS supervisor_id,
    e.supervisor_name AS supervisor_name,
    st.date_key AS date_key,
    d.full_date AS visit_date,
    toStartOfMonth(d.full_date) AS visit_month,
    st.store_type_id AS store_type_id,
    st.store_category_id AS store_category_id,
    st.msl AS msl,
    st.mbq AS mbq,
    st.stock_qty AS stock_qty,
    st.damaged_stock AS damaged_stock,
    st.lost_stock AS lost_stock,
    st.expiry_stock AS expiry_stock,
    st.sku_available AS sku_available,
    st.sku_available_flag AS sku_available_flag,
    st.stock_type AS stock_type
FROM {{ ref('int_stock_lines') }} AS st
INNER JOIN {{ ref('dim_product') }} AS p
    ON st.product_id = p.product_id
INNER JOIN {{ ref('dim_date') }} AS d
    ON st.date_key = d.date_key
INNER JOIN {{ ref('dim_store') }} AS ds
    ON st.store_id = ds.store_id
INNER JOIN {{ ref('dim_employee') }} AS e
    ON st.emp_id = e.emp_id
WHERE d.full_date >= toDate('2026-01-01')
  AND d.full_date <= today()
