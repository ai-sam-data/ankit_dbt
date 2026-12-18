SELECT MID
FROM {{ source('bronze', 'T_StoreCoverage') }}
WHERE VisitDate IS NOT NULL
  AND toDate(VisitDate) >= toDate('2026-01-01')
  AND toDate(VisitDate) <= today()
GROUP BY MID
HAVING uniqExact(tuple(StoreId, EmpId, toDate(VisitDate))) > 1
