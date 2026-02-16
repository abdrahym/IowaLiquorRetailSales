{{ config(materialized='ephemeral') }}
WITH category_base AS (
    SELECT
        CASE
            WHEN TRY_CAST(category AS DOUBLE) IS NOT NULL 
                THEN CAST(CAST(FLOOR(CAST(category AS DOUBLE)) AS BIGINT) AS VARCHAR)
            ELSE category
        END AS category,
        category_name
    FROM {{ ref('sales_sources') }}
    WHERE category_name IS NOT NULL
    GROUP BY 1,2
)    

SELECT 
    category,
    category_name,
    FIRST_VALUE(category_name) OVER (
        PARTITION BY category 
        ORDER BY LENGTH(category_name) DESC
    ) AS category_name_general
FROM category_base
GROUP BY 1,2
ORDER BY 1
