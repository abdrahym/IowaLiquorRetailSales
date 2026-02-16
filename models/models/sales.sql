SELECT 
    sal.invoice_and_item_number,
    sal.date,
    sal.store_number,
    sto.store_name,
    sto.address,
    sto.city,
    sto.county_number,
    sto.county,
    sto.zip_code,
    sto.store_location,
    sto.longitude,
    sto.latitude,
    sal.category,
    cat.category_name,
    sal.vendor_number,
    ven.vendor_name,
    sal.item_number,
    ite.item_description,
    sal.pack,
    sal.bottle_volume_ml,
    sal.state_bottle_cost,
    sal.state_bottle_retail,
    sal.bottles_sold,
    sal.sale_dollars,
    sal.volume_sold_liters,
    sal.volume_sold_gallons
FROM {{ ref('sales_sources') }} AS sal
LEFT JOIN {{ ref('stores') }} AS sto
    ON sal.store_number = sto.store_number
LEFT JOIN {{ ref('category') }} AS cat
    ON sal.category = cat.category
LEFT JOIN {{ ref('items') }} AS ite
    ON sal.item_number = ite.item_number
LEFT JOIN {{ ref('vendor') }} AS ven
    ON sal.vendor_number = ven.vendor_number
ORDER BY 2,1