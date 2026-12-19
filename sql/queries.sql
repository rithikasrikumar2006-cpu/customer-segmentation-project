-- =====================================================
-- Customer Segmentation Project - SQL (PostgreSQL syntax)
-- Run AFTER notebook 01 (uses data/clean_retail.csv)
-- =====================================================

-- 0. Create table and load data
CREATE TABLE orders (
    InvoiceNo    VARCHAR(20),
    StockCode    VARCHAR(20),
    Description  VARCHAR(255),
    Quantity     INT,
    InvoiceDate  TIMESTAMP,
    UnitPrice    NUMERIC(10,2),
    CustomerID   INT,
    Country      VARCHAR(50),
    Revenue      NUMERIC(12,2),
    Month        VARCHAR(10)
);
-- pgAdmin: right-click table > Import/Export, or:
-- \copy orders FROM 'data/clean_retail.csv' CSV HEADER;

-- 1. KPIs
SELECT SUM(Revenue)                          AS total_revenue,
       COUNT(DISTINCT InvoiceNo)             AS total_orders,
       COUNT(DISTINCT CustomerID)            AS customers,
       SUM(Revenue)/COUNT(DISTINCT InvoiceNo) AS avg_order_value
FROM orders;

-- 2. Monthly revenue + month-over-month growth (window function: LAG)
WITH monthly AS (
    SELECT DATE_TRUNC('month', InvoiceDate) AS month, SUM(Revenue) AS revenue
    FROM orders GROUP BY 1
)
SELECT month, revenue,
       LAG(revenue) OVER (ORDER BY month) AS prev_month,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS growth_pct
FROM monthly ORDER BY month;

-- 3. Top 10 customers by spend (RANK)
SELECT CustomerID, SUM(Revenue) AS total_spent,
       RANK() OVER (ORDER BY SUM(Revenue) DESC) AS rnk
FROM orders GROUP BY CustomerID
ORDER BY rnk LIMIT 10;

-- 4. Top 5 products in each country (CTE + ROW_NUMBER)
WITH p AS (
    SELECT Country, Description, SUM(Revenue) AS revenue,
           ROW_NUMBER() OVER (PARTITION BY Country ORDER BY SUM(Revenue) DESC) AS rn
    FROM orders GROUP BY Country, Description
)
SELECT * FROM p WHERE rn <= 5 ORDER BY Country, rn;

-- 5. Repeat vs one-time customers
WITH c AS (
    SELECT CustomerID, COUNT(DISTINCT InvoiceNo) AS n_orders FROM orders GROUP BY CustomerID
)
SELECT CASE WHEN n_orders = 1 THEN 'One-time' ELSE 'Repeat' END AS customer_type,
       COUNT(*) AS customers
FROM c GROUP BY 1;

-- 6. Pareto: share of revenue from top 20% customers (NTILE)
WITH cust AS (
    SELECT CustomerID, SUM(Revenue) AS spend,
           NTILE(5) OVER (ORDER BY SUM(Revenue) DESC) AS bucket
    FROM orders GROUP BY CustomerID
)
SELECT bucket, COUNT(*) AS customers,
       ROUND(100.0 * SUM(spend) / SUM(SUM(spend)) OVER (), 1) AS revenue_pct
FROM cust GROUP BY bucket ORDER BY bucket;

-- 7. RFM in pure SQL
WITH base AS (
    SELECT CustomerID,
           (SELECT MAX(InvoiceDate)::date + 1 FROM orders) - MAX(InvoiceDate)::date AS recency,
           COUNT(DISTINCT InvoiceNo) AS frequency,
           SUM(Revenue) AS monetary
    FROM orders GROUP BY CustomerID
)
SELECT *,
       NTILE(5) OVER (ORDER BY recency DESC)  AS r_score,
       NTILE(5) OVER (ORDER BY frequency)     AS f_score,
       NTILE(5) OVER (ORDER BY monetary)      AS m_score
FROM base;

-- 8. Cohort: first purchase month vs later activity
WITH first_buy AS (
    SELECT CustomerID, DATE_TRUNC('month', MIN(InvoiceDate)) AS cohort FROM orders GROUP BY 1
)
SELECT f.cohort,
       DATE_TRUNC('month', o.InvoiceDate) AS activity_month,
       COUNT(DISTINCT o.CustomerID) AS active_customers
FROM orders o JOIN first_buy f USING (CustomerID)
GROUP BY 1, 2 ORDER BY 1, 2;
