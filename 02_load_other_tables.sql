/* Step 2 of 4 | Load products, orders, order_items, order_item_refunds into practice_db.
   website_sessions must already be loaded. Run the whole script once. */
USE practice_db;
SET DATEFORMAT mdy;
GO

DROP TABLE IF EXISTS order_item_refunds, order_items, orders, products;
DROP TABLE IF EXISTS stg_products, stg_orders, stg_order_items, stg_refunds;
GO

CREATE TABLE stg_products    (product_id VARCHAR(20), created_at VARCHAR(30), product_name VARCHAR(100));
CREATE TABLE stg_orders      (order_id VARCHAR(20), created_at VARCHAR(30), website_session_id VARCHAR(20), user_id VARCHAR(20),
                              primary_product_id VARCHAR(20), items_purchased VARCHAR(10), price_usd VARCHAR(20), cogs_usd VARCHAR(20));
CREATE TABLE stg_order_items (order_item_id VARCHAR(20), created_at VARCHAR(30), order_id VARCHAR(20), product_id VARCHAR(20),
                              is_primary_item VARCHAR(5), price_usd VARCHAR(20), cogs_usd VARCHAR(20));
CREATE TABLE stg_refunds     (order_item_refund_id VARCHAR(20), created_at VARCHAR(30), order_item_id VARCHAR(20), order_id VARCHAR(20), refund_amount_usd VARCHAR(20));
GO

BULK INSERT stg_products    FROM 'C:\Users\USER\Desktop\AnalystLab Week2\products.csv'           WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', CODEPAGE='65001');
BULK INSERT stg_orders      FROM 'C:\Users\USER\Desktop\AnalystLab Week2\orders_mav.csv'         WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', CODEPAGE='65001');
BULK INSERT stg_order_items FROM 'C:\Users\USER\Desktop\AnalystLab Week2\order_items.csv'        WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', CODEPAGE='65001');
BULK INSERT stg_refunds     FROM 'C:\Users\USER\Desktop\AnalystLab Week2\order_item_refunds.csv' WITH (FORMAT='CSV', FIRSTROW=2, FIELDTERMINATOR=',', CODEPAGE='65001');
GO

CREATE TABLE products (
    product_id INT NOT NULL PRIMARY KEY, created_at DATETIME NOT NULL, product_name VARCHAR(100) NOT NULL);

CREATE TABLE orders (
    order_id INT NOT NULL PRIMARY KEY, created_at DATETIME NOT NULL,
    website_session_id INT NOT NULL REFERENCES website_sessions(website_session_id), user_id INT NOT NULL,
    primary_product_id INT NOT NULL REFERENCES products(product_id), items_purchased INT NOT NULL,
    price_usd DECIMAL(10,2) NOT NULL, cogs_usd DECIMAL(10,2) NOT NULL);

CREATE TABLE order_items (
    order_item_id INT NOT NULL PRIMARY KEY, created_at DATETIME NOT NULL,
    order_id INT NOT NULL REFERENCES orders(order_id), product_id INT NOT NULL REFERENCES products(product_id),
    is_primary_item TINYINT NOT NULL, price_usd DECIMAL(10,2) NOT NULL, cogs_usd DECIMAL(10,2) NOT NULL);

CREATE TABLE order_item_refunds (
    order_item_refund_id INT NOT NULL PRIMARY KEY, created_at DATETIME NOT NULL,
    order_item_id INT NOT NULL REFERENCES order_items(order_item_id), order_id INT NOT NULL REFERENCES orders(order_id),
    refund_amount_usd DECIMAL(10,2) NOT NULL);
GO

INSERT products SELECT CAST(product_id AS INT), TRY_CONVERT(DATETIME, created_at, 101), product_name FROM stg_products;

INSERT orders
SELECT CAST(order_id AS INT), TRY_CONVERT(DATETIME, created_at, 101), CAST(website_session_id AS INT), CAST(user_id AS INT),
       CAST(primary_product_id AS INT), CAST(items_purchased AS INT), CAST(price_usd AS DECIMAL(10,2)), CAST(cogs_usd AS DECIMAL(10,2))
FROM stg_orders;

INSERT order_items
SELECT CAST(order_item_id AS INT), TRY_CONVERT(DATETIME, created_at, 101), CAST(order_id AS INT), CAST(product_id AS INT),
       CAST(is_primary_item AS TINYINT), CAST(price_usd AS DECIMAL(10,2)), CAST(cogs_usd AS DECIMAL(10,2))
FROM stg_order_items;

INSERT order_item_refunds
SELECT CAST(order_item_refund_id AS INT), TRY_CONVERT(DATETIME, created_at, 101), CAST(order_item_id AS INT), CAST(order_id AS INT),
       CAST(refund_amount_usd AS DECIMAL(10,2))
FROM stg_refunds;
GO

DROP TABLE stg_products, stg_orders, stg_order_items, stg_refunds;
CREATE INDEX ix_orders_session ON orders(website_session_id);
CREATE INDEX ix_items_order    ON order_items(order_id);
CREATE INDEX ix_refunds_item   ON order_item_refunds(order_item_id);
GO

-- CHECK: expect 4 / 472871 / 32313 / 40025 / 1731
SELECT 'products' AS tbl, COUNT(*) AS row_count FROM products
UNION ALL SELECT 'website_sessions', COUNT(*) FROM website_sessions
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_item_refunds', COUNT(*) FROM order_item_refunds;

-- CHECK: expect 32313 | 1938509.75 | 59.99 | 1731 | 85338.69
SELECT (SELECT COUNT(DISTINCT order_id) FROM orders)          AS q1_orders,
       (SELECT SUM(price_usd) FROM orders)                    AS q2_revenue,
       (SELECT CAST(AVG(price_usd) AS DECIMAL(10,2)) FROM orders) AS q10_aov,
       (SELECT COUNT(*) FROM order_item_refunds)              AS q8_refund_count,
       (SELECT SUM(refund_amount_usd) FROM order_item_refunds) AS q8_refund_value;
