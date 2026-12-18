{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='product_id'
) }}

-- Build the available product key dimension from observed stock records.
-- The migrated ClickHouse sources contain ProductId but no product master
-- or product-name lookup, so this dimension intentionally exposes the key only.
SELECT DISTINCT
    assumeNotNull(product_id) AS product_id
FROM {{ ref('int_stock_lines') }}
WHERE product_id IS NOT NULL
