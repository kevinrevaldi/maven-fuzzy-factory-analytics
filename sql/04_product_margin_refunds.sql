-- Q4: Product economics — margin, cross-sell role, refund rate
-- Business question: which products make money, and which leak it back?
SELECT
    p.product_name,
    COUNT(DISTINCT oi.order_item_id)                                AS items_sold,
    SUM(CASE WHEN oi.is_primary_item = '1' THEN 1 ELSE 0 END)       AS as_primary,
    SUM(CASE WHEN oi.is_primary_item = '0' THEN 1 ELSE 0 END)       AS as_cross_sell,
    ROUND(SUM(CAST(oi.price_usd AS REAL)), 2)                       AS revenue_usd,
    ROUND(SUM(CAST(oi.price_usd AS REAL) - CAST(oi.cogs_usd AS REAL)), 2) AS gross_margin_usd,
    ROUND(100.0 * SUM(CAST(oi.price_usd AS REAL) - CAST(oi.cogs_usd AS REAL)) / SUM(CAST(oi.price_usd AS REAL)), 1) AS margin_pct,
    COUNT(DISTINCT r.order_item_refund_id)                          AS refunds,
    ROUND(100.0 * COUNT(DISTINCT r.order_item_refund_id) / COUNT(DISTINCT oi.order_item_id), 2) AS refund_rate_pct,
    ROUND(COALESCE(SUM(CAST(r.refund_amount_usd AS REAL)), 0), 2)   AS refunded_usd
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN order_item_refunds r ON r.order_item_id = oi.order_item_id
GROUP BY p.product_name
ORDER BY revenue_usd DESC;
