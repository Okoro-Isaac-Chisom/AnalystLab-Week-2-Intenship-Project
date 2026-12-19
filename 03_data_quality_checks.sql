/* Step 3 of 4 | Data quality checks (Task 1). Every issue count should be 0.
   Database: practice_db (SQL Server). Run each query separately and compare with the expected value in the comment. */
USE practice_db;
GO

/* ------------------------- PART C: DATA QUALITY CHECKS (Task 1) -------------------------
   Expected: row counts 4 / 472,871 / 32,313 / 40,025 / 1,731 and zero in every check below. */
SELECT 'products' AS tbl, COUNT(*) AS row_count FROM products
UNION ALL SELECT 'website_sessions', COUNT(*) FROM website_sessions
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_item_refunds', COUNT(*) FROM order_item_refunds;

SELECT 'null dates (orders)'         AS chk, COUNT(*) AS issues FROM orders WHERE created_at IS NULL
UNION ALL SELECT 'duplicate order_id',          COUNT(*) - COUNT(DISTINCT order_id) FROM orders
UNION ALL SELECT 'orders without session',      COUNT(*) FROM orders o WHERE NOT EXISTS (SELECT 1 FROM website_sessions s WHERE s.website_session_id = o.website_session_id)
UNION ALL SELECT 'orders without items',        COUNT(*) FROM orders o WHERE NOT EXISTS (SELECT 1 FROM order_items i WHERE i.order_id = o.order_id)
UNION ALL SELECT 'order total <> sum of items', COUNT(*) FROM orders o JOIN (SELECT order_id, SUM(price_usd) p FROM order_items GROUP BY order_id) i ON i.order_id = o.order_id WHERE o.price_usd <> i.p
UNION ALL SELECT 'refund > item price',         COUNT(*) FROM order_item_refunds r JOIN order_items i ON i.order_item_id = r.order_item_id WHERE r.refund_amount_usd > i.price_usd;
GO

