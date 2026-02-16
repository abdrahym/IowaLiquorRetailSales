{{ config(materialized='ephemeral') }}
WITH vendor_base AS (
    SELECT
        CASE
            WHEN TRY_CAST(vendor_number AS DOUBLE) IS NOT NULL 
                THEN CAST(CAST(FLOOR(CAST(vendor_number AS DOUBLE)) AS BIGINT) AS VARCHAR)
            ELSE vendor_number
        END AS vendor_number,
        vendor_name
    FROM {{ ref('sales_sources') }}
    WHERE vendor_name IS NOT NULL
    GROUP BY 1,2
)    

SELECT 
    vendor_number,
    vendor_name,
    FIRST_VALUE(vendor_name) OVER (
        PARTITION BY vendor_number 
        ORDER BY LENGTH(vendor_name) DESC
    ) AS vendor_name_general
FROM vendor_base
GROUP BY 1,2
ORDER BY 1