{{ config(materialized='ephemeral') }}

WITH sources_not_null AS (
    SELECT 
        store_number,
        store_name,
        address,
        city,
        county_number,
        county,
        zip_code AS raw_zip_code,
        store_location
    FROM {{ ref('sales_sources') }}
    WHERE 
        store_number IS NOT NULL 
        AND store_name IS NOT NULL
),

cleaned_data AS (
    SELECT 
        store_number,
        store_name,
        address,
        city,
        county_number,
        county,
        CASE 
            WHEN raw_zip_code = '712-2' THEN '51529' 
            WHEN raw_zip_code LIKE '%-%' THEN LPAD(SPLIT_PART(raw_zip_code, '-', 1), 5, '0')
            WHEN TRY_CAST(raw_zip_code AS DOUBLE) IS NOT NULL 
                 THEN LPAD(CAST(FLOOR(CAST(raw_zip_code AS DOUBLE)) AS VARCHAR), 5, '0')
            ELSE LEFT(raw_zip_code, 5)
        END AS zip_code,
        store_location
    FROM sources_not_null
),

best_county_pair AS (
    SELECT 
        store_number,
        county_number,
        county,
        COUNT(*) as cnt_pair,
        -- Ranking berdasarkan seberapa sering PASANGAN ini muncul
        ROW_NUMBER() OVER(PARTITION BY store_number ORDER BY COUNT(*) DESC) as rn_pair
    FROM cleaned_data
    WHERE 
        county_number IS NOT NULL 
        AND county IS NOT NULL -- Pastikan kita hanya mengambil pasangan yang lengkap
    GROUP BY store_number, county_number, county
),

frequency_calc AS (
    SELECT 
        store_number,
        store_name,
        address,
        city,
        -- Simpan data asli untuk cadangan (fallback)
        county_number as original_county_number, 
        county as original_county_name,
        zip_code,
        store_location,
        COUNT(*) OVER(PARTITION BY store_number, address, zip_code, store_location) as loc_frequency
    FROM cleaned_data
),

ranked_data AS (
    SELECT 
        fc.*,
        -- Ambil pasangan terbaik
        bcp.county_number as fixed_county_number,
        bcp.county as fixed_county_name,
        ROW_NUMBER() OVER(
            PARTITION BY fc.store_number 
            ORDER BY 
                (fc.store_location IS NOT NULL) DESC, 
                fc.loc_frequency DESC,
                fc.zip_code DESC
        ) as rn
    FROM frequency_calc fc
    -- Join ke logika pasangan terbaik
    LEFT JOIN best_county_pair bcp 
        ON fc.store_number = bcp.store_number 
        AND bcp.rn_pair = 1
)

SELECT 
    store_number, 
    store_name, 
    address, 
    city,
    -- 1. Gunakan pasangan terbaik (konsisten number & nama)
    -- 2. Jika tidak ada pasangan valid, fallback ke data asli baris tersebut
    COALESCE(fixed_county_number, original_county_number) AS county_number,
    COALESCE(fixed_county_name, original_county_name) AS county,
    zip_code, 
    store_location
FROM ranked_data
WHERE rn = 1