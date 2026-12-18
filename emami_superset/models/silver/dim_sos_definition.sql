{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='sos_definition_id'
) }}

SELECT
    -- Keys
    d.SOSDefinitionId AS sos_definition_id,
    d.SOSDefinitionCode AS sos_definition_code,
    d.SOSDefinitionName AS sos_definition_name,

    -- Header level (e.g. Category)
    CASE d.SOSHeaderTable
        WHEN 'Master_Category'    THEN 'Category'
        WHEN 'Master_SubCategory' THEN 'SubCategory'
        WHEN 'Master_Brand'       THEN 'Brand'
        WHEN 'Master_SubBrand'    THEN 'SubBrand'
        ELSE d.SOSHeaderTable
    END AS header_type,
    d.SOSHeaderLable AS header_label,

    -- Child level (e.g. Brand)
    CASE d.SOSChildTable
        WHEN 'Master_Category'    THEN 'Category'
        WHEN 'Master_SubCategory' THEN 'SubCategory'
        WHEN 'Master_Brand'       THEN 'Brand'
        WHEN 'Master_SubBrand'    THEN 'SubBrand'
        ELSE d.SOSChildTable
    END AS child_type,
    d.SOSChildLable AS child_label,

    -- Reporting behaviour
    coalesce(d.SOSDefSequence, 0) AS display_order,
    coalesce(d.SOSCheckAssortment, false) AS checks_assortment,
    coalesce(d.SOSMSLOnly, false) AS msl_only

FROM {{ source('bronze', 'Master_ShareOfShelfDefinition') }} AS d
