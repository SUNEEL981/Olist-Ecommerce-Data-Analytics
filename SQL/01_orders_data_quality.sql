-- Project: E-Commerce Business Intelligence
-- Database: ecommerce_analytics
-- Step: Orders Data Quality Checks

USE ecommerce_analytics;

SELECT COUNT(*) AS total_rows
FROM orders;

SELECT *
FROM orders
LIMIT 10;



-- 1. Total rows and unique order IDs
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_order_ids
FROM orders;

-- 2. Check missing values
SELECT
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(order_status IS NULL) AS missing_status,
    SUM(order_purchase_timestamp IS NULL) AS missing_purchase_date
FROM orders;

-- 3. Order status distribution
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- 4. Date range
SELECT
    MIN(order_purchase_timestamp) AS first_order,
    MAX(order_purchase_timestamp) AS last_order
FROM orders;
