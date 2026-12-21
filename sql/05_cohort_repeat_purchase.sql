-- Q5: Repeat behaviour — do customers come back, and what is a repeat buyer worth?
-- Business question: is growth coming from new buyers or returning ones?
WITH user_orders AS (
    SELECT
        user_id,
        COUNT(*)                                   AS orders_count,
        SUM(CAST(price_usd AS REAL))               AS total_spend,
        MIN(created_at)                            AS first_order_at,
        MAX(created_at)                            AS last_order_at
    FROM orders
    GROUP BY user_id
)
SELECT
    CASE WHEN orders_count = 1 THEN 'One-time buyer' ELSE 'Repeat buyer' END AS segment,
    COUNT(*)                                            AS customers,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM user_orders), 1) AS pct_of_customers,
    SUM(orders_count)                                   AS orders,
    ROUND(SUM(total_spend), 2)                          AS revenue_usd,
    ROUND(AVG(total_spend), 2)                          AS avg_customer_value
FROM user_orders
GROUP BY segment
ORDER BY segment;

-- Monthly revenue trend (for the dashboard time series)
SELECT
    substr(created_at, 1, 7)                            AS month,
    COUNT(*)                                            AS orders,
    ROUND(SUM(CAST(price_usd AS REAL)), 2)              AS revenue_usd,
    ROUND(SUM(CAST(price_usd AS REAL) - CAST(cogs_usd AS REAL)), 2) AS gross_margin_usd,
    ROUND(AVG(CAST(price_usd AS REAL)), 2)              AS avg_order_value
FROM orders
GROUP BY month
ORDER BY month;
