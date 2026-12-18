{{ config(severity='warn') }}

SELECT store_id, visit_date, sos_definition_id
FROM {{ ref('rpt_sos_lines') }}
WHERE product_facing > shelf_facing
