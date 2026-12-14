USE Supply_Chain_DB;

-- Product category profitability analysis
SELECT
    category,
    COUNT(*) AS total_order_items,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(profit), 2) AS avg_profit_per_item,
    ROUND(
        SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS loss_making_item_percentage
FROM dataco_cleaned
GROUP BY category
ORDER BY total_revenue DESC;
