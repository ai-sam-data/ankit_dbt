{{ config(
    materialized='table',
    engine='MergeTree()',
    order_by='store_id'
) }}

SELECT
    -- Keys
    coalesce(sm.StoreId, 0) AS store_id,
    sm.StoreCode AS store_code,
    coalesce(sm.StoreUniqueCode, '') AS store_unique_code,
    sm.StoreName AS store_name,
    coalesce(sm.Address, '') AS address,
    sm.Pincode AS pincode,

    -- Region
    rm.RegionId AS region_id,
    rm.RegionCode AS region_code,
    rm.RegionName AS region_name,

    -- Country
    com.CountryId AS country_id,
    com.CountryCode AS country_code,
    com.CountryName AS country_name,

    -- State
    ms.StateId AS state_id,
    ms.StateCode AS state_code,
    ms.StateName AS state_name,

    -- City
    ar.CityId AS city_id,
    ar.CityCode AS city_code,
    ar.CityName AS city_name,

    -- Channel
    ch.ChannelId AS channel_id,
    ch.ChannelCode AS channel_code,
    ch.ChannelName AS channel_name,

    -- Chain
    chm.ChainId AS chain_id,
    chm.ChainCode AS chain_code,
    chm.ChainName AS chain_name,

    -- Store classification
    sty.StoreTypeId AS store_type_id,
    sty.StoreTypeCode AS store_type_code,
    sty.StoreType AS store_type,

    sm.StoreCategoryId AS store_category_id,
    msc.StoreCategory AS store_category,

    sm.StoreClassId AS store_class_id,
    scl.StoreClass AS store_class,

    -- Location
    sm.Location AS area,
    sm.Latitude AS latitude,
    sm.Longitude AS longitude,
    sm.Active AS active,

    -- -- Images
    -- sm.GeoTagPicture AS profile_pic,
    -- sm.GeoTagPicture AS geo_tag_picture,

    -- -- Camera
    -- CASE
    --     WHEN coalesce(sm.CameraAllow, 0) = 1 THEN 'Y'
    --     ELSE 'N'
    -- END AS camera_allow,

    -- Customer / distributor
    sm.EmamiCustCode AS emami_cust_code,
    dm.DistributorId AS distributor_id,
    dm.DistributorCode AS distributor_code,
    dm.DistributorName AS distributor,

    -- Account hierarchy
    sm.AccountLayer AS account_layer,
    sm.Territory AS territory,

    -- Sales territory hierarchy
    st1.StLayerOneId AS st_layer_one_id,
    st1.StLayerOneName AS st_layer_one_name,

    st2.StLayerTwoId AS st_layer_two_id,
    st2.StLayerTwoName AS st_layer_two_name,

    st3.StLayerThreeId AS st_layer_three_id,
    st3.StLayerThreeName AS st_layer_three_name,

    st4.StLayerFourId AS st_layer_four_id,
    st4.StLayerFourName AS st_layer_four_name

FROM {{ source('bronze', 'Master_Store') }} AS sm

LEFT JOIN {{ source('bronze', 'Master_City') }} AS ar
    ON sm.CityId = ar.CityId

LEFT JOIN {{ source('bronze', 'Master_State') }} AS ms
    ON ar.StateId = ms.StateId

LEFT JOIN {{ source('bronze', 'Master_Region') }} AS rm
    ON ms.RegionId = rm.RegionId

LEFT JOIN {{ source('bronze', 'Master_Country') }} AS com
    ON rm.CountryId = com.CountryId

LEFT JOIN {{ source('bronze', 'Master_Channel') }} AS ch
    ON sm.ChannelId = ch.ChannelId

LEFT JOIN {{ source('bronze', 'Master_Chain') }} AS chm
    ON sm.ChainId = chm.ChainId

LEFT JOIN {{ source('bronze', 'Master_StoreType') }} AS sty
    ON sm.StoreTypeId = sty.StoreTypeId

LEFT JOIN {{ source('bronze', 'Master_StoreCategory') }} AS msc
    ON sm.StoreCategoryId = msc.StoreCategoryId

LEFT JOIN {{ source('bronze', 'Master_StoreClass') }} AS scl
    ON sm.StoreClassId = scl.StoreClassId

LEFT JOIN {{ source('bronze', 'Master_Distributor') }} AS dm
    ON sm.DistributorId = dm.DistributorId

LEFT JOIN {{ source('bronze', 'Master_SalesTerritoryLayerFour') }} AS st4
    ON sm.StLayerFourId = st4.StLayerFourId

LEFT JOIN {{ source('bronze', 'Master_SalesTerritoryLayerThree') }} AS st3
    ON st4.StLayerThreeId = st3.StLayerThreeId

LEFT JOIN {{ source('bronze', 'Master_SalesTerritoryLayerTwo') }} AS st2
    ON st3.StLayerTwoId = st2.StLayerTwoId

LEFT JOIN {{ source('bronze', 'Master_SalesTerritoryLayerOne') }} AS st1
    ON st2.StLayerOneId = st1.StLayerOneId