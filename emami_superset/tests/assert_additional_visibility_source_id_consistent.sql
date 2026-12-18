SELECT Id
FROM {{ source('additional_visibility', 'T_AdditionalVisibility') }}
WHERE Present = 1
GROUP BY Id
HAVING uniqExact(tuple(MID, BrandId, DisplayId, Remark, ImageUrl, CreateDate, UpdateDate)) > 1
