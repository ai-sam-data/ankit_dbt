{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='(menu_id, visibility_definition_id)',
    settings={'allow_nullable_key': 1}
) }}

SELECT
    d.VisibilityDefinitionId AS visibility_definition_id,
    d.MenuId AS menu_id,
    d.VisibilityDefinitionName AS visibility_definition_name,
    m.MenuName AS menu_name
FROM {{ source('bronze', 'Master_VisibilityDefinition') }} AS d
INNER JOIN {{ source('bronze', 'Master_Menu') }} AS m
    ON d.MenuId = m.MenuId
