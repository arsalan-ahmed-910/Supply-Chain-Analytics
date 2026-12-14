USE Supply_Chain_DB;

-- 1. Check missing values in important columns
SELECT
    COUNT(*) AS total_records,
    SUM(`order date (DateOrders)` IS NULL OR `order date (DateOrders)` = '') AS missing_order_dates,
    SUM(`shipping date (DateOrders)` IS NULL OR `shipping date (DateOrders)` = '') AS missing_shipping_dates,
    SUM(Sales IS NULL OR Sales = '') AS missing_sales,
    SUM(`Order Profit Per Order` IS NULL OR `Order Profit Per Order` = '') AS missing_profit,
    SUM(`Order Region` IS NULL OR `Order Region` = '') AS missing_region
FROM dataco_import_raw;

-- 2. Check duplicate order item IDs
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_item_id) AS unique_order_items,
    COUNT(*) - COUNT(DISTINCT order_item_id) AS duplicate_records
FROM dataco_cleaned;


-- 3. Check invalid sales values
SELECT COUNT(*) AS invalid_sales
FROM dataco_cleaned
WHERE sales <= 0;


-- 4. Check negative profit records
SELECT COUNT(*) AS negative_profit_records
FROM dataco_cleaned
WHERE profit < 0;


-- 5. Check invalid quantities
SELECT COUNT(*) AS invalid_quantity
FROM dataco_cleaned
WHERE quantity <= 0;


-- 6. Check missing values in cleaned data
SELECT
    SUM(order_date IS NULL) AS missing_order_dates,
    SUM(shipping_date IS NULL) AS missing_shipping_dates,
    SUM(region IS NULL OR region = '') AS missing_regions,
    SUM(shipping_mode IS NULL OR shipping_mode = '') AS missing_shipping_modes
FROM dataco_cleaned;