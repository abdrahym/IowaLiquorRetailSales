SELECT
    item_number,
    item_description_general AS item_description
FROM {{ ref('items_collc_cte') }}
GROUP BY 1,2
ORDER BY 1

