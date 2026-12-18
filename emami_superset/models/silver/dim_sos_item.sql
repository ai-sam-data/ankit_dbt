{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='sos_item_key'
) }}

WITH items AS (

    -- Header side
    SELECT
        CASE h.SOSHeaderTable
            WHEN 'Master_Category'    THEN 'Category'
            WHEN 'Master_SubCategory' THEN 'SubCategory'
            WHEN 'Master_Brand'       THEN 'Brand'
            WHEN 'Master_SubBrand'    THEN 'SubBrand'
            ELSE h.SOSHeaderTable
        END AS item_type,
        h.SOSHeaderValue AS item_id,
        h.SOSHeaderName AS item_name,
        coalesce(h.UpdateDate, h.CreateDate) AS changed_at
    FROM {{ source('bronze', 'T_ShareOfShelfHeader') }} AS h

    UNION ALL

    -- Child side
    SELECT
        CASE c.SOSChildTable
            WHEN 'Master_Category'    THEN 'Category'
            WHEN 'Master_SubCategory' THEN 'SubCategory'
            WHEN 'Master_Brand'       THEN 'Brand'
            WHEN 'Master_SubBrand'    THEN 'SubBrand'
            ELSE c.SOSChildTable
        END AS item_type,
        c.SOSChildValue AS item_id,
        c.SOSChildName AS item_name,
        coalesce(c.UpdateDate, c.CreateDate) AS changed_at
    FROM {{ source('bronze', 'T_ShareOfShelfChild') }} AS c
)

SELECT
    -- Keys
    cityHash64(ifNull(item_type, ''), ifNull(toString(item_id), '')) AS sos_item_key,
    item_type,
    item_id,

    -- Latest name wins (items can be renamed)
    argMax(item_name, changed_at) AS item_name

FROM items
GROUP BY item_type, item_id
