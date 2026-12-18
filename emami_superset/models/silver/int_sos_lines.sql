{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='(mid, sos_child_id)' ,
    settings={'allow_nullable_key': 1}
) }}

WITH valid_emp AS (
    SELECT emp_id
    FROM {{ ref('dim_employee') }}
    WHERE NOT startsWithUTF8(lowerUTF8(emp_name), 'test')   -- confirm column name (see below)
),

cov AS (
    SELECT
        MID                              AS mid,
        assumeNotNull(StoreId)           AS store_id,
        assumeNotNull(EmpId)             AS emp_id,
        assumeNotNull(VisitDate)         AS visit_dt,
        toDate(assumeNotNull(VisitDate)) AS visit_date
    FROM {{ source('bronze', 'T_StoreCoverage') }}
    WHERE VisitDate >= toDateTime('2026-01-01 00:00:00')
      AND toDate(VisitDate) <= today()
      AND StoreId IN (SELECT store_id FROM {{ ref('dim_store') }})
      AND EmpId   IN (SELECT emp_id   FROM valid_emp)
),

target_ranges AS (
    -- Reduce the target history to one row per store and definition before
    -- attaching it to visit-level SOS lines.
    SELECT
        StoreId AS store_id,
        SOSDefinitionId AS sos_definition_id,
        groupArray(tuple(toDate(FromDate), toDate(ToDate), SOSTarget)) AS ranges
    FROM {{ source('bronze', 'Mapping_StoreShareOfShelfTarget') }}
    GROUP BY StoreId, SOSDefinitionId
),

lines AS (
    SELECT
        cov.mid, cov.store_id, cov.emp_id, cov.visit_dt, cov.visit_date,
        h.SOSId              AS sos_id,
        c.Id                 AS sos_child_id,
        d.SOSDefinitionId    AS sos_definition_id,
        d.SOSDefinitionName  AS sos_definition_name,
        CASE h.SOSHeaderTable
            WHEN 'Master_Category'    THEN 'Category'
            WHEN 'Master_SubCategory' THEN 'SubCategory'
            WHEN 'Master_Brand'       THEN 'Brand'
            WHEN 'Master_SubBrand'    THEN 'SubBrand'
            ELSE h.SOSHeaderTable      -- never let an unknown type become NULL
        END                  AS header_item_type,
        h.SOSHeaderValue     AS header_item_id,
        h.SOSHeaderName      AS header_item_name,
        CASE c.SOSChildTable
            WHEN 'Master_Category'    THEN 'Category'
            WHEN 'Master_SubCategory' THEN 'SubCategory'
            WHEN 'Master_Brand'       THEN 'Brand'
            WHEN 'Master_SubBrand'    THEN 'SubBrand'
            ELSE c.SOSChildTable
        END                  AS child_item_type,
        c.SOSChildValue      AS child_item_id,
        c.SOSChildName       AS child_item_name,
        h.SOSHeaderFacing    AS header_facing,
        c.ChildTotalFacing   AS child_total_facing,
        c.ChildSelfFacing    AS child_self_facing
    FROM {{ source('bronze', 'T_ShareOfShelfHeader') }} AS h
    INNER JOIN cov
            ON h.MID = cov.mid
    INNER JOIN {{ source('bronze', 'T_ShareOfShelfChild') }} AS c
            ON h.SOSId = c.SOSId
    INNER JOIN {{ source('bronze', 'Master_ShareOfShelfDefinition') }} AS d
            ON d.SOSDefinitionId = c.SOSDefinitionId
),

matched AS (
    SELECT
        l.*,
        arraySort(
            x -> x.1,
            arrayFilter(
                -- Treat target bounds as inclusive calendar dates. The
                -- source stores them at midnight, so timestamp comparison
                -- would incorrectly exclude visits later on ToDate.
                x -> x.1 <= l.visit_date AND x.2 >= l.visit_date,
                t.ranges
            )
        ) AS matching_target_ranges
    FROM lines AS l
    LEFT JOIN target_ranges AS t
           ON t.sos_definition_id = l.sos_definition_id
          AND t.store_id         = l.store_id
)

SELECT
    mid, store_id, emp_id, visit_date,
    sos_id, sos_child_id,
    sos_definition_id, sos_definition_name,
    header_item_type, header_item_id, header_item_name,
    child_item_type,  child_item_id,  child_item_name,
    header_facing, child_total_facing, child_self_facing,
    if(
        empty(matching_target_ranges),
        NULL,
        tupleElement(arrayElement(matching_target_ranges, -1), 1)
    ) AS sos_target_from_date,
    if(
        empty(matching_target_ranges),
        NULL,
        tupleElement(arrayElement(matching_target_ranges, -1), 2)
    ) AS sos_target_to_date,
    if(
        empty(matching_target_ranges),
        0,
        coalesce(tupleElement(arrayElement(matching_target_ranges, -1), 3), 0)
    ) AS sos_target
FROM matched
