-- Q2: Channel performance — which traffic sources convert and earn?
-- Business question: where should the marketing budget go?
SELECT
    COALESCE(NULLIF(ws.utm_source, ''), '(direct/organic)')   AS utm_source,
    COALESCE(NULLIF(ws.utm_campaign, ''), '(none)')           AS utm_campaign,
    ws.device_type,
    COUNT(DISTINCT ws.website_session_id)                     AS sessions,
    COUNT(DISTINCT o.order_id)                                AS orders,
    ROUND(100.0 * COUNT(DISTINCT o.order_id) / COUNT(DISTINCT ws.website_session_id), 2) AS conversion_pct,
    ROUND(SUM(CAST(o.price_usd AS REAL)), 2)                  AS revenue_usd,
    ROUND(SUM(CAST(o.price_usd AS REAL) - CAST(o.cogs_usd AS REAL)), 2) AS gross_margin_usd,
    ROUND(SUM(CAST(o.price_usd AS REAL)) / COUNT(DISTINCT ws.website_session_id), 2) AS revenue_per_session
FROM website_sessions ws
LEFT JOIN orders o ON o.website_session_id = ws.website_session_id
GROUP BY 1, 2, 3
HAVING sessions >= 500
ORDER BY revenue_usd DESC;
