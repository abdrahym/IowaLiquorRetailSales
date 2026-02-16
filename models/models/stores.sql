SELECT 
    store_number,
    store_name,
    address,
    city,
    county_number,
    county,
    zip_code,
    store_location,
    CAST(str_split(replace(replace(store_location, 'POINT(', ''), ')', ''), ' ')[1] AS DOUBLE) AS longitude,
    CAST(str_split(replace(replace(store_location, 'POINT(', ''), ')', ''), ' ')[2] AS DOUBLE) AS latitude

FROM {{ ref('store_collc_cte') }} 
GROUP BY 1,2,3,4,5,6,7,8
ORDER BY 1 ASC