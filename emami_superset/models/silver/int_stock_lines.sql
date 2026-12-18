{{ config(
    materialized='table',
    engine='MergeTree()',
    partition_by='toYYYYMM(visit_date)',
    order_by='(visit_date, store_id, emp_id, product_id, mid)',
    settings={'allow_nullable_key': 1}
) }}

WITH coverage AS (
    SELECT
        MID AS mid,
        StoreId AS store_id,
        EmpId AS emp_id,
        StoreTypeId AS store_type_id,
        assumeNotNull(toDate(VisitDate)) AS visit_date
    FROM {{ source('bronze', 'T_StoreCoverage') }}
    WHERE VisitDate IS NOT NULL
      AND toDate(VisitDate) >= toDate('2026-01-01')
      AND toDate(VisitDate) <= today()
)

SELECT
    c.mid AS mid,
    c.store_id AS store_id,
    c.emp_id AS emp_id,
    toYYYYMMDD(c.visit_date) AS date_key,
    c.visit_date AS visit_date,
    c.store_type_id AS store_type_id,
    s.store_category_id AS store_category_id,
    assumeNotNull(ts.ProductId) AS product_id,
    ts.MSL AS msl,
    ts.MBQ AS mbq,
    ts.StockQty AS stock_qty,
    ts.DamagedStock AS damaged_stock,
    ts.LostStock AS lost_stock,
    ts.ExpiryStock AS expiry_stock,
    toLowCardinality(if(ifNull(ts.StockQty, 0) >= 1, 'Y', 'N')) AS sku_available,
    toUInt8(ifNull(ts.StockQty, 0) >= 1) AS sku_available_flag,
    toLowCardinality('Parinaam') AS stock_type
FROM {{ source('bronze', 'T_StockSingleKPI') }} AS ts
INNER JOIN coverage AS c
    ON ts.MID = c.mid
INNER JOIN {{ ref('dim_store') }} AS s
    ON c.store_id = s.store_id
INNER JOIN {{ ref('dim_employee') }} AS e
    ON c.emp_id = e.emp_id
WHERE lowerUTF8(e.emp_name) NOT LIKE 'test%'
  AND ts.ProductId IS NOT NULL
