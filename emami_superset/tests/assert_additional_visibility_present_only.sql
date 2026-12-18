SELECT additional_visibility_id
FROM {{ ref('fct_additional_visibility') }}
WHERE present_flag != 1 OR present != 'Y'
