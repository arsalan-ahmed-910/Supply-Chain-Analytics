USE Supply_Chain_DB;

-- 1. Check total records
SELECT COUNT(*) AS total_records
FROM dataco_import_raw;

-- 2. Check table structure
DESCRIBE dataco_import_raw;

-- 3. Preview raw dataset
SELECT *
FROM dataco_import_raw
LIMIT 10;

-- 4. Check date range
SELECT
    MIN(`order date (DateOrders)`) AS earliest_order_date,
    MAX(`order date (DateOrders)`) AS latest_order_date
FROM dataco_import_raw;