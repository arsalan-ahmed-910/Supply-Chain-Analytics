USE Supply_Chain_DB;

-- Monthly business performance analysis
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS order_month,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(profit), 2) AS average_profit_per_item
FROM dataco_cleaned
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;