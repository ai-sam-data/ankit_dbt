{{ config(
    materialized='table',
    engine='MergeTree()',
    partition_by='toYYYYMM(visit_date)',
    order_by='(visit_date, store_id, mid, vid)',
    settings={'allow_nullable_key': 1}
) }}

WITH coverage AS (
    SELECT
        MID AS mid,
        StoreId AS store_id,
        EmpId AS emp_id,
        assumeNotNull(toDate(VisitDate)) AS visit_date
    FROM {{ source('bronze', 'T_StoreCoverage') }}
    WHERE VisitDate IS NOT NULL
      AND toDate(VisitDate) >= toDate('2026-01-01')
      AND toDate(VisitDate) <= today()
),

images AS (
    SELECT
        VId AS vid,
        any(VisibilityImage1) AS image_file_1,
        any(VisibilityImage2) AS image_file_2
    FROM {{ source('bronze', 'T_VisibilityImages') }}
    GROUP BY VId
)

SELECT
    ts.VId AS vid,
    c.mid AS mid,
    c.store_id AS store_id,
    c.emp_id AS emp_id,
    toYYYYMMDD(c.visit_date) AS date_key,
    c.visit_date AS visit_date,
    ts.MenuId AS menu_id,
    ts.VisibilityDefinitionId AS visibility_definition_id,
    ts.VisibilityId AS visibility_id,
    ts.VisibilityTable AS visibility_table,
    toInt64OrNull(toString(ts.VisibilityValue)) AS visibility_value_id,
    toUInt8(ifNull(ts.Present, 0) != 0) AS present_flag,
    toLowCardinality(if(ifNull(ts.Present, 0) = 0, 'N', 'Y')) AS present,
    if(
        ifNull(ts.Present, 0) = 0,
        toNullable(toInt64(ts.VisibilityReasonId)),
        CAST(NULL, 'Nullable(Int64)')
    ) AS reason_id,
    i.image_file_1 AS image_file_1,
    i.image_file_2 AS image_file_2
FROM {{ source('bronze', 'T_Visibility') }} AS ts
INNER JOIN coverage AS c
    ON ts.MID = c.mid
INNER JOIN {{ ref('dim_store') }} AS s
    ON c.store_id = s.store_id
INNER JOIN {{ ref('dim_employee') }} AS e
    ON c.emp_id = e.emp_id
LEFT JOIN images AS i
    ON ts.VId = i.vid
WHERE lowerUTF8(e.emp_name) NOT LIKE 'test%'
