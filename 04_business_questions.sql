/* Step 4 of 4 | Task 2 business questions Q1-Q10 plus supporting queries
   Database: practice_db (SQL Server). Run each query separately and compare with the expected value in the comment. */
USE practice_db;
GO

/* ------------------------- PART D: TASK 2 BUSINESS QUESTIONS ------------------------- */

-- Q1. Total number of unique orders                                  (expected 32,313)
SELECT COUNT(DISTINCT order_id) AS total_orders FROM orders;

-- Q2. Total revenue                                                   (expected 1,938,509.75)
SELECT SUM(price_usd) AS total_revenue,
       SUM(price_usd - cogs_usd) AS gross_profit,
       CAST(100.0 * SUM(price_usd - cogs_usd) / SUM(price_usd) AS DECIMAL(5,1)) AS gross_margin_pct
FROM orders;

-- Q3. Top five products by revenue (the data only has four products)
SELECT TOP 5 p.product_name, SUM(oi.price_usd) AS revenue, COUNT(*) AS units_sold
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY revenue DESC;

-- Q4. Product performance (no category column exists, so each product is its own type)
SELECT p.product_name,
       SUM(oi.is_primary_item) AS orders_as_primary_item,
       COUNT(*) AS units_sold,
       SUM(oi.price_usd) AS revenue,
       CAST(100.0 * SUM(oi.price_usd - oi.cogs_usd) / SUM(oi.price_usd) AS DECIMAL(5,1)) AS margin_pct,
       CAST(100.0 * SUM(oi.price_usd) / SUM(SUM(oi.price_usd)) OVER () AS DECIMAL(5,1)) AS revenue_share_pct
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY revenue DESC;

-- Q5. Sessions by marketing source (NULL utm_source = non-paid: organic search if a referrer exists, otherwise direct)
SELECT CASE WHEN utm_source IS NOT NULL THEN utm_source
            WHEN http_referer IS NOT NULL THEN 'organic_search'
            ELSE 'direct' END AS channel,
       COUNT(*) AS sessions,
       CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,1)) AS share_pct
FROM website_sessions
GROUP BY CASE WHEN utm_source IS NOT NULL THEN utm_source
              WHEN http_referer IS NOT NULL THEN 'organic_search'
              ELSE 'direct' END
ORDER BY sessions DESC;
-- gsearch 316,035 | bsearch 62,823 | organic_search 43,411 | direct 39,917 | socialbook 10,685

-- Q6. Sessions by device type                                         (desktop 327,027 | mobile 145,844)
SELECT device_type, COUNT(*) AS sessions,
       CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,1)) AS share_pct
FROM website_sessions
GROUP BY device_type
ORDER BY sessions DESC;

-- Q7. Session-to-order conversion rate                                (expected 6.83%)
SELECT COUNT(DISTINCT s.website_session_id) AS sessions,
       COUNT(DISTINCT o.order_id)           AS orders,
       CAST(100.0 * COUNT(DISTINCT o.order_id) / COUNT(DISTINCT s.website_session_id) AS DECIMAL(5,2)) AS conversion_rate_pct
FROM website_sessions s
LEFT JOIN orders o ON o.website_session_id = s.website_session_id;

-- Q8. Total number and value of refunds                               (expected 1,731 and 85,338.69)
SELECT COUNT(*) AS refund_count, SUM(refund_amount_usd) AS refund_value,
       CAST(100.0 * SUM(refund_amount_usd) / (SELECT SUM(price_usd) FROM orders) AS DECIMAL(5,2)) AS refund_pct_of_revenue
FROM order_item_refunds;

-- Q8b. Refund rate by product
SELECT p.product_name,
       COUNT(DISTINCT oi.order_item_id) AS items_sold,
       COUNT(DISTINCT r.order_item_id)  AS items_refunded,
       CAST(100.0 * COUNT(DISTINCT r.order_item_id) / COUNT(DISTINCT oi.order_item_id) AS DECIMAL(5,2)) AS refund_rate_pct,
       COALESCE(SUM(r.refund_amount_usd), 0) AS refund_value
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN order_item_refunds r ON r.order_item_id = oi.order_item_id
GROUP BY p.product_name
ORDER BY refund_rate_pct DESC;

-- Q9. Highest and lowest revenue months
--     Note: Mar 2012 and Mar 2015 are partial months; the second query excludes them.
WITH monthly AS (
    SELECT CONVERT(CHAR(7), created_at, 126) AS yr_month, SUM(price_usd) AS revenue, COUNT(*) AS orders
    FROM orders
    GROUP BY CONVERT(CHAR(7), created_at, 126)
)
SELECT 'highest' AS type, yr_month, revenue, orders FROM monthly WHERE revenue = (SELECT MAX(revenue) FROM monthly)
UNION ALL
SELECT 'lowest',  yr_month, revenue, orders FROM monthly WHERE revenue = (SELECT MIN(revenue) FROM monthly);
-- highest: 2014-12 (144,823.02) | lowest: 2012-03 (2,999.40, partial launch month)

WITH monthly AS (
    SELECT CONVERT(CHAR(7), created_at, 126) AS yr_month, SUM(price_usd) AS revenue
    FROM orders
    WHERE created_at >= '2012-04-01' AND created_at < '2015-03-01'     -- full months only
    GROUP BY CONVERT(CHAR(7), created_at, 126)
)
SELECT 'lowest full month' AS type, yr_month, revenue FROM monthly WHERE revenue = (SELECT MIN(revenue) FROM monthly);
-- 2012-04 (4,949.01)

-- Full monthly revenue series (feeds the Power BI line chart)
SELECT CONVERT(CHAR(7), created_at, 126) AS yr_month, COUNT(*) AS orders, SUM(price_usd) AS revenue
FROM orders GROUP BY CONVERT(CHAR(7), created_at, 126) ORDER BY yr_month;

-- Q10. Average order value                                            (expected 59.99)
SELECT CAST(AVG(price_usd) AS DECIMAL(10,2)) AS avg_order_value FROM orders;

/* ------------------------- PART E: EXTRA QUERIES BEHIND THE INSIGHTS ------------------------- */

-- Conversion by device                                                (desktop 8.50% | mobile 3.09%)
SELECT s.device_type, COUNT(*) AS sessions, COUNT(o.order_id) AS orders,
       CAST(100.0 * COUNT(o.order_id) / COUNT(*) AS DECIMAL(5,2)) AS conversion_rate_pct
FROM website_sessions s LEFT JOIN orders o ON o.website_session_id = s.website_session_id
GROUP BY s.device_type;

-- Conversion by channel and campaign
SELECT COALESCE(s.utm_source, CASE WHEN s.http_referer IS NOT NULL THEN 'organic_search' ELSE 'direct' END) AS channel,
       s.utm_campaign, COUNT(*) AS sessions, COUNT(o.order_id) AS orders,
       CAST(100.0 * COUNT(o.order_id) / COUNT(*) AS DECIMAL(5,2)) AS conversion_rate_pct
FROM website_sessions s LEFT JOIN orders o ON o.website_session_id = s.website_session_id
GROUP BY COALESCE(s.utm_source, CASE WHEN s.http_referer IS NOT NULL THEN 'organic_search' ELSE 'direct' END), s.utm_campaign
ORDER BY sessions DESC;

-- New vs repeat sessions                                              (new 6.64% | repeat 7.83%)
SELECT s.is_repeat_session, COUNT(*) AS sessions, COUNT(o.order_id) AS orders,
       CAST(100.0 * COUNT(o.order_id) / COUNT(*) AS DECIMAL(5,2)) AS conversion_rate_pct
FROM website_sessions s LEFT JOIN orders o ON o.website_session_id = s.website_session_id
GROUP BY s.is_repeat_session;

-- Yearly revenue, orders, AOV and conversion
SELECT YEAR(s.created_at) AS yr, COUNT(DISTINCT s.website_session_id) AS sessions, COUNT(o.order_id) AS orders,
       SUM(o.price_usd) AS revenue, CAST(AVG(o.price_usd) AS DECIMAL(10,2)) AS aov,
       CAST(100.0 * COUNT(o.order_id) / COUNT(*) AS DECIMAL(5,2)) AS conversion_rate_pct
FROM website_sessions s LEFT JOIN orders o ON o.website_session_id = s.website_session_id
GROUP BY YEAR(s.created_at) ORDER BY yr;

-- Single-item vs two-item orders                                       (AOV 50.82 vs 89.25)
SELECT items_purchased, COUNT(*) AS orders, CAST(AVG(price_usd) AS DECIMAL(10,2)) AS aov
FROM orders GROUP BY items_purchased ORDER BY items_purchased;
