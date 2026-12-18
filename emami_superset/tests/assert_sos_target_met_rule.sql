WITH expected AS (
    SELECT
        store_id,
        visit_date,
        sos_definition_id,
        achieved_sos,
        if(
            ifNull(shelf_facing, 0) <= 0 OR isNull(target_sos),
            CAST(NULL, 'Nullable(UInt8)'),
            toUInt8(
                divideDecimal(
                    toDecimal256(product_facing, 8),
                    toDecimal256(greatest(ifNull(shelf_facing, 0), 1), 8),
                    8
                ) * 100 > target_sos
            )
        ) AS expected_achieved_sos
    FROM {{ ref('rpt_sos_lines') }}
)

SELECT store_id, visit_date, sos_definition_id
FROM expected
WHERE (achieved_sos IS NULL AND expected_achieved_sos IS NOT NULL)
   OR (achieved_sos IS NOT NULL AND expected_achieved_sos IS NULL)
   OR achieved_sos != expected_achieved_sos
