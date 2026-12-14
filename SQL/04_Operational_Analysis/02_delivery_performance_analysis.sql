USE Supply_Chain_DB;

-- Delivery performance analysis
SELECT
    delivery_status,
    COUNT(*) AS total_order_items,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dataco_cleaned),
        2
    ) AS percentage_of_items,
    ROUND(AVG(DATEDIFF(shipping_date, order_date)), 2)
        AS avg_shipping_days,
    ROUND(AVG(profit), 2) AS avg_profit
FROM dataco_cleaned
GROUP BY delivery_status
ORDER BY total_order_items DESC;