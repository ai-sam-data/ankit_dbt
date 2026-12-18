{{ config(
    materialized='table',
    engine='MergeTree()',
    partition_by='toYYYYMM(visit_date)',
    order_by='(visit_date, mid, vid, visibility_question_id)',
    settings={'allow_nullable_key': 1}
) }}

SELECT
    p.vid AS vid,
    p.mid AS mid,
    p.date_key AS date_key,
    p.visit_date AS visit_date,
    p.store_id AS store_id,
    p.emp_id AS emp_id,
    q.VisibilityQuestionId AS visibility_question_id,
    any(mq.VisibilityQuestionName) AS visibility_question,
    any(q.VisibilityAnswerName) AS visibility_answer
FROM {{ source('bronze', 'T_VisibilityQuestion') }} AS q
INNER JOIN {{ ref('int_paid_visibility') }} AS p
    ON q.VId = p.vid
LEFT JOIN {{ source('bronze', 'Master_VisibilityQuestion') }} AS mq
    ON q.VisibilityQuestionId = mq.VisibilityQuestionId
WHERE p.visit_date >= toDate('2026-01-01')
  AND p.visit_date <= today()
GROUP BY
    p.vid,
    p.mid,
    p.date_key,
    p.visit_date,
    p.store_id,
    p.emp_id,
    q.VisibilityQuestionId
