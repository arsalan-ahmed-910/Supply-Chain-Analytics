USE Supply_Chain_DB;

-- Shipping mode performance analysis
SELECT
    shipping_mode,
    COUNT(*) AS total_order_items,
    ROUND(AVG(sales), 2) AS avg_sales,
    ROUND(AVG(profit), 2) AS avg_profit,
    ROUND(AVG(DATEDIFF(shipping_date, order_date)), 2)
        AS avg_shipping_days
FROM dataco_cleaned
GROUP BY shipping_mode
ORDER BY total_order_items DESC;