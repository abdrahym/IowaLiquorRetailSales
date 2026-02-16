SELECT 
    invoice_and_item_number,
    date,
    store_number,
    TRIM(UPPER(store_name)) AS store_name,
    TRIM(UPPER(address)) AS address,
    TRIM(UPPER(city)) AS city,
    zip_code,
    store_location,
    county_number,
    TRIM(UPPER(county)) AS county,
    CASE
        WHEN TRY_CAST(category AS DOUBLE) IS NOT NULL 
            THEN CAST(CAST(FLOOR(CAST(category AS DOUBLE)) AS BIGINT) AS VARCHAR)
        ELSE category
    END AS category,
    category_name,
    CASE
        WHEN TRY_CAST(vendor_number AS DOUBLE) IS NOT NULL 
            THEN CAST(CAST(FLOOR(CAST(vendor_number AS DOUBLE)) AS BIGINT) AS VARCHAR)
        ELSE vendor_number
    END AS vendor_number,
    vendor_name,
    item_number,
    item_description,
    pack,
    bottle_volume_ml,
    state_bottle_cost,
    state_bottle_retail,
    bottles_sold,
    sale_dollars,
    volume_sold_liters,
    volume_sold_gallons
FROM {{ source('dtsources', 'sales_to_2025') }}
