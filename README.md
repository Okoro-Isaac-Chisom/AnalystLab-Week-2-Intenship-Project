# Maven Fuzzy Factory: E-commerce Sales Performance Analysis

AnalystLab Africa Experience Lab | Week 2 | Track 1: Data Analytics

## Overview
An end-to-end analysis of Maven Fuzzy Factory, an online toy retailer, covering March 2012 to March 2015. The project cleans and validates the data, answers 10 business questions in SQL Server, presents the results in an interactive Power BI dashboard, and turns the findings into recommendations for management.

## Dataset
| File | Rows | Description |
|---|---|---|
| website_sessions.csv | 472,871 | Website visits, with traffic source, campaign and device |
| orders_mav.csv | 32,313 | Customer orders |
| order_items.csv | 40,025 | Individual items in each order |
| order_item_refunds.csv | 1,731 | Refunded items |
| products.csv | 4 | Product catalogue |

`website_pageviews.csv` was not used, because none of the Track 1 questions need it.

## Tools
SQL Server (T-SQL), Power BI Desktop (DAX), Python (pandas, for validation), Excel.

## Data cleaning and validation
- Checked every table for nulls, duplicate rows and duplicate primary keys. None found.
- Confirmed that every foreign key matches a record (no orphan rows) and every order links to exactly one session.
- Confirmed that order totals equal the sum of their items, and that no refund exceeds its item price.
- Converted text dates (m/d/yyyy) to datetime.
- Found that 83,328 blank `utm_source` values were the literal text `NULL` in the file. Converted them to real NULLs. These sessions are non-paid traffic, labelled organic search (referrer present) or direct (no referrer).

## Key results
| Metric | Value |
|---|---|
| Total orders | 32,313 |
| Total revenue | $1,938,509.75 |
| Average order value | $59.99 |
| Website sessions | 472,871 |
| Conversion rate | 6.83% |
| Refunds | 1,731 ($85,338.69) |

## Key insights
1. **Mobile is the biggest gap.** It brings 30.8% of sessions but converts at 3.09%, against 8.50% on desktop.
2. **Social traffic underperforms.** Socialbook converts at 3.21%, and its pilot campaign at only 1.08%.
3. **Brand and organic traffic convert best**, at about 7.5% or higher.
4. **Growth is strong.** Revenue rose from $129K (2012) to $1.08M (2014), and conversion from 4.14% to 7.22%.
5. **Q4 and January are the peak.** December 2014 was the best month, at $144,823.
6. **Bundles are worth more.** Two-item orders average $89.25, against $50.82 for single-item orders.
7. **Refunds need attention.** The Birthday Sugar Panda has the highest refund rate (6.04%).

## Repository contents
```
/sql                 SQL Server scripts: table creation, data load, quality checks, Q1-Q10
/cleaned_data        Cleaned CSV files
/dashboard           Power BI file (.pbix) and dashboard screenshot
/report              Analytical report (PDF)
README.md
```

## Dashboard
The Power BI dashboard has six KPI cards (Total Orders, Total Revenue, Total Refunds, Average Order Value, Website Sessions, Conversion Rate) and six visuals: Revenue by Month, Top Performing Products, Sales by Product, Sessions by Marketing Channel, Sessions by Device Type and Refund Analysis. Slicers cover year, device, marketing channel and product.

![Dashboard](dashboard/dashboard.png)

## Limitations
March 2012 and March 2015 are partial months. The data has no refund reasons and no marketing spend, so channel profitability can't be assessed.

## Author
Okoro Isaac Chisom | www.linkedin.com/in/isaac-chisom-okoro

#AnalystLabAfrica
