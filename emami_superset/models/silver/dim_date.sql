-- models/dimensions/dim_date.sql

{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='full_date'
) }}

SELECT
    toYYYYMMDD(date) AS date_key,
    date AS full_date,

    toYear(date) AS year,
    toQuarter(date) AS quarter,
    toMonth(date) AS month,

    arrayElement(
        [
            'January',
            'February',
            'March',
            'April',
            'May',
            'June',
            'July',
            'August',
            'September',
            'October',
            'November',
            'December'
        ],
        toMonth(date)
    ) AS month_name,

    toWeek(date) AS week,

    toDayOfMonth(date) AS day,

    toDayOfWeek(date) AS day_of_week,

    arrayElement(
        [
            'Monday',
            'Tuesday',
            'Wednesday',
            'Thursday',
            'Friday',
            'Saturday',
            'Sunday'
        ],
        toDayOfWeek(date)
    ) AS day_name,

    if(toDayOfWeek(date) IN (6, 7), 1, 0) AS is_weekend

FROM
(
    SELECT
        toDate('2025-01-01') + number AS date
    FROM numbers(
        dateDiff(
            'day',
            toDate('2025-01-01'),
            today()
        ) + 1
    )
)