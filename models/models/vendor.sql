SELECT
    vendor_number,
    vendor_name_general AS vendor_name
FROM {{ ref('vendor_collc_cte') }}
GROUP BY 1,2
ORDER BY 1