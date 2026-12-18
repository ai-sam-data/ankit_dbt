{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='emp_id'
) }}

SELECT
    -- Employee
    coalesce(em.Id, 0) AS emp_id,
    em.PositionCode AS position_code,
    em.LegacyCode AS emp_code,
    em.EmployeeName AS emp_name,
    em.Gender AS gender,

    -- Designation
    dm.DesignationId AS designation_id,
    dm.DesignationName AS designation_name,

    em.UserName AS user_name,

    -- Supervisor
    em1.Id AS supervisor_id,
    em1.LegacyCode AS supervisor_code,
    em1.EmployeeName AS supervisor_name,

    -- Manager
    em2.Id AS manager_id,
    em2.LegacyCode AS manager_code,
    em2.EmployeeName AS manager_name,

    -- Senior Manager
    em3.Id AS sr_manager_id,
    em3.LegacyCode AS sr_manager_code,
    em3.EmployeeName AS sr_manager_name,

    -- BA Status
    CASE
        WHEN dateDiff('month', em.BirthDate, today()) > 3
            THEN 'Tenured'
        ELSE 'New Hire'
    END AS ba_status,

    -- Dates
    toDate(em.BirthDate) AS birth_date,
    toDate(em.ResignDate) AS resign_date,
    toDate(em.JoinDate) AS doj,
    toDate(em.JoinDate) AS join_date,

    -- City
    cm.CityId AS city_id,
    cm.CityCode AS city_code,
    cm.CityName AS city_name,

    -- State
    st.StateId AS state_id,
    st.StateCode AS state_code,
    st.StateName AS state_name,

    -- Region
    rm.RegionId AS region_id,
    rm.RegionCode AS region_code,
    rm.RegionName AS region_name,

    -- Country
    co.CountryId AS country_id,
    co.CountryName AS country_name,

    -- Right
    ri.RightId AS right_id,
    ri.RightName AS right_name

FROM {{ source('bronze', 'AspNetUsers') }} AS em

LEFT JOIN {{ source('bronze', 'AspNetUsers') }} AS em1
    ON em.ManagerId = em1.Id

LEFT JOIN {{ source('bronze', 'AspNetUsers') }} AS em2
    ON em1.ManagerId = em2.Id

LEFT JOIN {{ source('bronze', 'AspNetUsers') }} AS em3
    ON em2.ManagerId = em3.Id

LEFT JOIN {{ source('bronze', 'Master_Designation') }} AS dm
    ON em.DesignationId = dm.DesignationId

LEFT JOIN {{ source('bronze', 'Master_City') }} AS cm
    ON em.CityId = cm.CityId

LEFT JOIN {{ source('bronze', 'Master_State') }} AS st
    ON cm.StateId = st.StateId

LEFT JOIN {{ source('bronze', 'Master_Region') }} AS rm
    ON st.RegionId = rm.RegionId

LEFT JOIN {{ source('bronze', 'Master_Country') }} AS co
    ON rm.CountryId = co.CountryId

LEFT JOIN {{ source('bronze', 'Right_Master') }} AS ri
    ON em.RightId = ri.RightId