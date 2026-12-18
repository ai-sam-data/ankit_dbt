
{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='mid',
    settings={'allow_nullable_key': 1}
) }}

WITH parsed AS
(
    SELECT
        jp.MID AS mid,
        jp.EmpId AS emp_id,
        sm.store_id AS store_id,
        toDate(jp.VisitDate) AS visit_date,

        parseDateTimeBestEffortOrNull(
            concat(
                toString(toDate(jp.VisitDate)),
                ' ',
                substring(toString(jp.InTime), 1, 8)
            )
        ) AS checkin_time,

        parseDateTimeBestEffortOrNull(
            concat(
                toString(toDate(jp.VisitDate)),
                ' ',
                substring(toString(jp.OutTime), 1, 8)
            )
        ) AS checkout_time,

        CASE
            WHEN jp.ReasonId = 0
                 OR nw.ForCoverage = true
            THEN 'Y'
            ELSE 'N'
        END AS covered_flag,

        CASE
            WHEN ifNull(st.executed_count, 0) > 0
            THEN 'Y'
            ELSE 'N'
        END AS executed_flag,

        CAST(NULL AS Nullable(Int32)) AS store_minutes

    FROM {{ source('bronze', 'T_StoreCoverage') }} AS jp

    LEFT JOIN
    (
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
),

calculated AS
(
    SELECT
        *,
        CASE
            WHEN checkin_time IS NULL
                 OR checkout_time IS NULL
                 OR checkout_time <= checkin_time
            THEN 0
            ELSE dateDiff('minute', checkin_time, checkout_time)
        END AS market_minutes
    FROM parsed
)

SELECT
    mid,
    emp_id,
    store_id,
    visit_date,
    checkin_time,
    checkout_time,
    covered_flag,
    executed_flag,
    market_minutes,
    store_minutes,
    1 AS execution_reason_id
FROM calculated
WHERE
    covered_flag = 'Y'
    AND executed_flag = 'Y'
