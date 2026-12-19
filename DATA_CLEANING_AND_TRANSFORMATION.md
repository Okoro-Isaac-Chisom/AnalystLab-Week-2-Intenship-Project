# Data Cleaning and Transformation Steps

Project: Maven Fuzzy Factory sales analysis (AnalystLab Africa, Week 2, Track 1). Tools: SQL Server, Power BI, Python (pandas) for independent validation.

## 1. Validation checks (all passed)
| Check | Result |
|---|---|
| Null values in orders, order_items, order_item_refunds, products | 0 |
| Duplicate rows in any table | 0 |
| Duplicate primary keys (order_id, order_item_id, order_item_refund_id, product_id, website_session_id) | 0 |
| order_items with no matching order | 0 |
| order_items with no matching product | 0 |
| Refunds with no matching order item or order | 0 |
| Orders with no matching website session | 0 |
| Orders with no items | 0 |
| Order price_usd equals the sum of its items' price_usd | True for all 32,313 orders |
| items_purchased equals the number of order_items rows | True for all orders |
| Refund amount greater than item price | 0 |
| Duplicate refunds for the same item | 0 |

## 2. Transformations applied
| # | Table | Issue | Action |
|---|---|---|---|
| 1 | All | `created_at` stored as text in m/d/yyyy h:mm format | Converted to DATETIME (`SET DATEFORMAT mdy` and `TRY_CONVERT(DATETIME, created_at, 101)` in SQL Server; ISO yyyy-mm-dd hh:mm:ss in the cleaned CSVs) |
| 2 | orders, order_items, order_item_refunds | Money columns loaded as text | Converted to DECIMAL(10,2) |
| 3 | website_sessions | 83,328 blank `utm_source`, `utm_campaign`, `utm_content` values were the literal text "NULL" | Converted to real NULLs with `NULLIF(col,'NULL')`. Without this, `IS NULL` returned 0 rows and Q5 showed a fake source called "NULL" |
| 4 | website_sessions | 39,917 `http_referer` values were also "NULL" text | Converted to real NULLs |
| 5 | website_sessions | NULL `utm_source` means non-paid traffic, so it cannot be left unlabelled | Added `traffic_channel` in the cleaned CSV and in query Q5: the paid source name if present; otherwise `organic_search` when a referrer exists (43,411 sessions) and `direct` when it does not (39,917 sessions) |
| 6 | All | Data types and keys | Primary keys and foreign keys defined in SQL Server (orders to sessions and products, order_items to orders and products, refunds to order_items and orders) |
| 7 | Power BI | Month and year needed for charts | Added `Order Month` (yyyy-MM) and `Order Year` calculated columns, and measures for KPIs |

## 3. Decisions and assumptions
- `website_pageviews.csv` was not used: none of the Track 1 questions need pageview data.
- The data has no category field, so each of the 4 products is treated as its own product type.
- March 2012 (launch) and March 2015 (data ends on the 19th) are partial months. Q9 reports the lowest month both ways.
- No rows were removed. Final row counts: products 4, website_sessions 472,871, orders 32,313, order_items 40,025, order_item_refunds 1,731.

## 4. Files
`cleaned_data/` holds the cleaned CSVs. SQL scripts in `sql/` reproduce the load and cleaning in SQL Server.
