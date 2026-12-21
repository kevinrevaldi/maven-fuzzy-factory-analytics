-- Q3: Landing page A/B test — /home vs /lander-1 (gsearch nonbrand)
-- Business question: did the new lander lift conversion enough to roll out?
WITH first_pageview AS (
    SELECT website_session_id, MIN(website_pageview_id) AS first_pv
    FROM website_pageviews
    GROUP BY website_session_id
),
lander AS (
    SELECT
        fp.website_session_id,
        wp.pageview_url AS landing_page
    FROM first_pageview fp
    JOIN website_pageviews wp ON wp.website_pageview_id = fp.first_pv
    WHERE wp.pageview_url IN ('/home', '/lander-1')
)
SELECT
    l.landing_page,
    COUNT(DISTINCT l.website_session_id)   AS sessions,
    COUNT(DISTINCT o.order_id)             AS orders,
    ROUND(100.0 * COUNT(DISTINCT o.order_id) / COUNT(DISTINCT l.website_session_id), 2) AS conversion_pct,
    ROUND(SUM(CAST(o.price_usd AS REAL)) / COUNT(DISTINCT l.website_session_id), 2) AS revenue_per_session
FROM lander l
JOIN website_sessions ws ON ws.website_session_id = l.website_session_id
LEFT JOIN orders o ON o.website_session_id = l.website_session_id
WHERE ws.utm_source = 'gsearch' AND ws.utm_campaign = 'nonbrand'
GROUP BY l.landing_page
ORDER BY l.landing_page;
