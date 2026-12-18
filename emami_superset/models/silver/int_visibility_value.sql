{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='(table_name, value_id)'
) }}

SELECT
    toLowCardinality('Master_Category') AS table_name,
    toInt64(CategoryId) AS value_id,
    CategoryName AS value_name
FROM {{ source('bronze', 'Master_Category') }}

UNION ALL

SELECT
    toLowCardinality('Master_SubCategory') AS table_name,
    toInt64(SubCategoryId) AS value_id,
    SubCategoryName AS value_name
FROM {{ source('bronze', 'Master_SubCategory') }}

UNION ALL

SELECT
    toLowCardinality('Master_Brand') AS table_name,
    toInt64(BrandId) AS value_id,
    BrandName AS value_name
FROM {{ source('bronze', 'Master_Brand') }}

UNION ALL

SELECT
    toLowCardinality('Master_SubBrand') AS table_name,
    toInt64(SubBrandId) AS value_id,
    SubBrandName AS value_name
FROM {{ source('bronze', 'Master_SubBrand') }}
