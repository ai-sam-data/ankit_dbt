SELECT
    store_id,
    visit_date,
    sos_definition_id
FROM {{ ref('rpt_sos_lines') }}
GROUP BY store_id, visit_date, sos_definition_id
HAVING count() > 1
