SELECT
    category,
    category_name_general AS category_name
FROM {{ ref('category_collc_cte') }}
GROUP BY 1,2
ORDER BY 1