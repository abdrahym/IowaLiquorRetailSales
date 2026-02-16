{{ config(materialized='ephemeral') }}

SELECT 
    item_number,
    item_description,
    FIRST_VALUE(item_description) OVER (
        PARTITION BY item_number 
        ORDER BY LENGTH(item_description) DESC
    ) AS item_description_general
FROM {{ ref('sales_sources') }}
GROUP BY 1,2
