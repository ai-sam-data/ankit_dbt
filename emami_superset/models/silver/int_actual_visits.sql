{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='mid',
    settings={'allow_nullable_key': 1}
) }}

WITH
    parseDateTimeBestEffortOrNull(
        concat(
            toString(toDate(jp.VisitDate)),
            ' ',
            substring(toString(jp.InTime), 1, 8)
        )
    ) AS in_datetime,

    parseDateTimeBestEffortOrNull(
        concat(
            toString(toDate(jp.VisitDate)),
            ' ',
            substring(toString(jp.OutTime), 1, 8)
        )
    ) AS out_datetime
    
SELECT
    jp.MID AS mid,
    jp.EmpId AS emp_id,
    sm.store_id AS store_id,
    toDate(jp.VisitDate) AS visit_date,


    in_datetime AS checkin_time,
    out_datetime AS checkout_time,

    --nonworking reason
        CASE
        WHEN jp.ReasonId = 0
             OR nw.ForCoverage = true
        THEN 0
        ELSE jp.ReasonId

    END AS nonworking_reason_id,
 
    -- Covered flag
    CASE
        WHEN jp.ReasonId = 0
             OR nw.ForCoverage = true
        THEN 'Y'
        ELSE 'N'
    END AS covered_flag,

    -- Executed flag
    CASE
        WHEN ifNull(st.executed_count, 0) > 0
        THEN 'Y'
        ELSE 'N'
    END AS executed_flag,

    -- Time spent in market
    CASE
        WHEN out_datetime IS NULL
             OR in_datetime IS NULL
             OR out_datetime <= in_datetime
        THEN 0
        ELSE dateDiff('minute', in_datetime, out_datetime)
    END AS market_minutes,

    CAST(NULL AS Nullable(Int32)) AS store_minutes,
    ifNull(jp.ReasonId, 0) AS coverage_reason_id,
    CAST( ifNull(jp.ReasonId, 0) AS Nullable(Int32)) AS execution_reason_id

FROM {{ source('bronze', 'T_StoreCoverage') }} AS jp


LEFT JOIN (
    SELECT
        MID,
        sum(ifNull(toInt32(LessThanMBQ), 0)) AS executed_count
    FROM {{ source('bronze', 'T_StockSingleKPI') }}
    GROUP BY MID
) AS st
    ON jp.MID = st.MID

LEFT JOIN {{ source('bronze', 'Master_NonWorkingReason') }} AS nw
    ON jp.ReasonId = nw.ReasonId

INNER JOIN {{ ref('dim_store') }} AS sm
    ON jp.StoreId = sm.store_id

INNER JOIN {{ ref('dim_employee') }} AS em
    ON jp.EmpId = em.emp_id

WHERE em.emp_name NOT LIKE 'test%'
  AND toDate(jp.VisitDate) >= toDate('2026-01-01')
  AND toDate(jp.VisitDate) <= today()

