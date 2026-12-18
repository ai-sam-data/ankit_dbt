{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='brand_id'
) }}

SELECT
    BrandId AS brand_id,
    BrandCode AS brand_code,
    BrandName AS brand_name,
    SubCategoryId AS sub_category_id,
    CompanyId AS company_id
FROM {{ source('bronze', 'Master_Brand') }}
