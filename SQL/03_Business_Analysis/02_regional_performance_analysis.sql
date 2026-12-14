USE Supply_Chain_DB;

-- Regional business performance
SELECT
    region,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(profit), 2) AS avg_profit_per_item,
    ROUND(
        SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS loss_making_item_percentage
FROM dataco_cleaned
GROUP BY region
ORDER BY total_revenue DESC;