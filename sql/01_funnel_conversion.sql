-- Q1: Conversion funnel — sessions -> product page -> cart -> shipping -> billing -> order
-- Business question: where do visitors drop off before buying?
WITH session_flags AS (
    SELECT
        ws.website_session_id,
        MAX(CASE WHEN wp.pageview_url = '/products' THEN 1 ELSE 0 END)          AS saw_products,
        MAX(CASE WHEN wp.pageview_url = '/the-original-mr-fuzzy' THEN 1 ELSE 0 END) AS saw_mr_fuzzy,
        MAX(CASE WHEN wp.pageview_url = '/cart' THEN 1 ELSE 0 END)              AS saw_cart,
        MAX(CASE WHEN wp.pageview_url = '/shipping' THEN 1 ELSE 0 END)          AS saw_shipping,
        MAX(CASE WHEN wp.pageview_url IN ('/billing', '/billing-2') THEN 1 ELSE 0 END) AS saw_billing,
        MAX(CASE WHEN wp.pageview_url = '/thank-you-for-your-order' THEN 1 ELSE 0 END) AS ordered
    FROM website_sessions ws
    LEFT JOIN website_pageviews wp ON wp.website_session_id = ws.website_session_id
    GROUP BY ws.website_session_id
)
SELECT
    COUNT(*)                                        AS sessions,
    SUM(saw_products)                               AS saw_products,
    SUM(saw_mr_fuzzy)                               AS saw_mr_fuzzy,
    SUM(saw_cart)                                   AS saw_cart,
    SUM(saw_shipping)                               AS saw_shipping,
    SUM(saw_billing)                                AS saw_billing,
    SUM(ordered)                                    AS orders,
    ROUND(100.0 * SUM(ordered) / COUNT(*), 2)       AS overall_conversion_pct,
    ROUND(100.0 * SUM(saw_cart) / NULLIF(SUM(saw_mr_fuzzy), 0), 2)      AS product_to_cart_pct,
    ROUND(100.0 * SUM(ordered) / NULLIF(SUM(saw_billing), 0), 2)        AS billing_to_order_pct
FROM session_flags;
