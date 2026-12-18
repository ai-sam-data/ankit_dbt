SELECT
    store_id,
    sos_definition_id,
    visit_month,
    target_sos
FROM {{ ref('rpt_sos_monthly') }}
WHERE measured_visits != compliance + non_compliance
   OR (measured_visits = 0 AND compliance_pct IS NOT NULL)
   OR (
       measured_visits > 0
       AND compliance_pct != round(100.0 * compliance / measured_visits, 2)
   )
