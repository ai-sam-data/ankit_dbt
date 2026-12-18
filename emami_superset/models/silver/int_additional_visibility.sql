{{ config(
    materialized='table',
    engine='MergeTree()',
    partition_by='toYYYYMM(visit_date)',
    order_by='(visit_date, mid, additional_visibility_id)',
    settings={'allow_nullable_key': 1}
) }}

WITH coverage_by_mid AS (
    -- The 2026 source check found repeated coverage rows for a MID, but only
    -- one distinct store/employee/visit-date combination per MID. Keep one
    -- compact row here; the singular test detects if that stops being true.
    SELECT
        MID AS mid,
        any(StoreId) AS store_id,
        any(EmpId) AS emp_id,
        any(toDate(VisitDate)) AS visit_date
    FROM {{ source('bronze', 'T_StoreCoverage') }}
    WHERE VisitDate IS NOT NULL
      AND toDate(VisitDate) >= toDate('2026-01-01')
      AND toDate(VisitDate) <= today()
    GROUP BY MID
),

additional_rows AS (
    -- Migrated source contains exact physical copies for repeated IDs.
    -- DISTINCT removes only exact copies; the unique-ID test below catches
    -- any future ID that arrives with conflicting payloads.
    SELECT DISTINCT
        Id AS additional_visibility_id,
        MID AS mid,
        BrandId AS brand_id,
        DisplayId AS display_id,
        Remark AS remark,
        ImageUrl AS image_file,
        CreateDate AS created_at,
        UpdateDate AS updated_at
    FROM {{ source('additional_visibility', 'T_AdditionalVisibility') }}
    WHERE Present = 1
)

SELECT
    {{ var('emami_project_id') }} AS project_id,
    a.additional_visibility_id AS additional_visibility_id,
    a.mid AS mid,
    c.store_id AS store_id,
    c.emp_id AS emp_id,
    toYYYYMMDD(c.visit_date) AS date_key,
    c.visit_date AS visit_date,
    a.brand_id AS brand_id,
    a.display_id AS display_id,
    a.remark AS remark,
    a.image_file AS image_file,
    a.created_at AS created_at,
    a.updated_at AS updated_at
FROM additional_rows AS a
INNER JOIN coverage_by_mid AS c
    ON a.mid = c.mid
