-- =====================================================
-- PROJECT: Olist E-Commerce Analytics
-- DATABASE: ecommerce_analytics
-- PURPOSE: Sales, Orders, Payments and Customer Analysis
-- =====================================================

USE ecommerce_analytics;



-- Section 11: Monthly Sales Trend Analysis



-- 11.1 Monthly revenue and order count

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(SUM(oi.freight_value), 2) AS freight_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY sales_month
ORDER BY sales_month;


-- 11.2 Top 10 months by product revenue

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.price), 2) AS product_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY sales_month
ORDER BY product_revenue DESC
LIMIT 10;


-- 11.3 Yearly sales summary

SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS product_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY sales_year
ORDER BY sales_year;

-- =====================================================
-- 2. ORDER STATUS ANALYSIS
-- =====================================================

SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders),
        2
    ) AS percentage_of_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- =====================================================
-- 3. PAYMENT METHOD ANALYSIS
-- =====================================================
-- 3.1 Payment summary by payment method

SELECT
    payment_type,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT order_id) AS unique_orders,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(AVG(payment_value), 2) AS avg_payment_value
FROM order_payments
GROUP BY payment_type
ORDER BY total_transactions DESC;

-- 3.2 Average order value for delivered orders

SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id),
        2
    ) AS avg_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';


-- 3.3 Orders with multiple payment records

SELECT
    order_id,
    COUNT(*) AS payment_records,
    ROUND(SUM(payment_value), 2) AS total_payment
FROM order_payments
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY payment_records DESC
LIMIT 10;


-- 3.4 Check undefined payment records

SELECT
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM order_payments
WHERE payment_type = 'not_defined'
  AND payment_value = 0;


-- 3.4 Flag unusual payment records

SELECT
    order_id,
    payment_type,
    payment_value,
    CASE
        WHEN payment_type = 'not_defined'
             AND payment_value = 0
        THEN 'Needs Investigation'
        ELSE 'Normal'
    END AS data_quality_flag
FROM order_payments
WHERE payment_type = 'not_defined'
   OR payment_value = 0;


-- =====================================================
-- SECTION 5: CUSTOMER REVIEW ANALYSIS
-- Purpose: Analyze customer satisfaction ratings
-- =====================================================

-- Count reviews for each rating
SELECT
    review_score,                 -- Rating from 1 to 5
    COUNT(*) AS total_reviews,    -- Number of reviews

    -- Percentage of reviews for each score
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM order_reviews),
        2
    ) AS percentage_of_reviews

FROM order_reviews

-- Group reviews by their rating
GROUP BY review_score

-- Show most common ratings first
ORDER BY total_reviews DESC;


-- Calculate overall average rating
SELECT
    ROUND(AVG(review_score), 2) AS average_review_score,
    COUNT(*) AS total_reviews
FROM order_reviews;



-- Section 6: Customer Analysis

USE ecommerce_analytics;

-- 6.1 Count unique customers

SELECT

    COUNT(DISTINCT customer_unique_id) AS unique_customers
   
FROM customers;


-- 6.2 Find the top 10 states by customer count

SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM customers
GROUP BY customer_state
ORDER BY total_customers DESC
LIMIT 10;


-- 6.3 Calculate customer percentage by state

SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS total_customers,
    ROUND(
        COUNT(DISTINCT customer_unique_id) * 100.0 /
        (SELECT COUNT(DISTINCT customer_unique_id)
         FROM customers),
        2
    ) AS customer_percentage
FROM customers
GROUP BY customer_state
ORDER BY total_customers DESC;

-- Check duplicate customer IDs

SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- Section 7: Product Analysis

USE ecommerce_analytics;

-- 7.1 Count total products

SELECT
    COUNT(*) AS total_products,
    COUNT(DISTINCT product_id) AS unique_products
FROM products;


-- 7.2 Find the top product categories by product count

SELECT
    COALESCE(product_category_name, 'Unknown') AS product_category,
    COUNT(*) AS total_products
FROM products
GROUP BY product_category_name
ORDER BY total_products DESC
LIMIT 10;


-- 7.3 Check missing values in product data

SELECT 
    COUNT(*) AS total_products,
    SUM(product_category_name IS NULL) AS missing_categories,
    SUM(product_weight_g IS NULL) AS missing_weights,
    SUM(product_length_cm IS NULL) AS missing_lengths,
    SUM(product_height_cm IS NULL) AS missing_heights,
    SUM(product_width_cm IS NULL) AS missing_widths
FROM products;


-- 7.4 Find the average product weight and dimensions

SELECT
    ROUND(AVG(product_weight_g), 2) AS avg_weight_g,
    ROUND(AVG(product_length_cm), 2) AS avg_length_cm,
    ROUND(AVG(product_height_cm), 2) AS avg_height_cm,
    ROUND(AVG(product_width_cm), 2) AS avg_width_cm
FROM products;

-- 12.1 Revenue by product category

SELECT
    COALESCE(ct.product_category_name_english, 'Unknown') AS product_category,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(SUM(oi.price), 2) AS product_revenue
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY product_category
ORDER BY product_revenue DESC;

-- 12.3 Top 10 categories by number of items sold

SELECT
    COALESCE(ct.product_category_name_english, 'Unknown') AS product_category,
    COUNT(*) AS items_sold
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY product_category
ORDER BY items_sold DESC
LIMIT 10;
-- Section 8: Seller Analysis



-- 8.1 Count total sellers

SELECT
    COUNT(*) AS total_sellers,
    COUNT(DISTINCT seller_id) AS unique_sellers
FROM sellers;


-- 8.2 Find the top 10 sellers by number of orders

SELECT
    oi.seller_id,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(SUM(oi.price), 2) AS product_revenue
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY oi.seller_id
ORDER BY total_orders DESC
LIMIT 10;


-- 8.3 Find the top 10 sellers by product revenue

SELECT
    oi.seller_id,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS product_revenue
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY oi.seller_id
ORDER BY product_revenue DESC
LIMIT 10;


-- 8.4 Compare seller performance by state

SELECT
    s.seller_state,
    COUNT(DISTINCT s.seller_id) AS total_sellers,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS product_revenue
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_state
ORDER BY product_revenue DESC;


SELECT 1;
SHOW INDEX FROM order_items;

SHOW INDEX FROM ecommerce_analytics.order_items;
SHOW INDEX FROM ecommerce_analytics.orders;
SHOW INDEX FROM ecommerce_analytics.sellers;

-- Check the order_items table structure
SHOW CREATE TABLE order_items;

-- Check the orders table structure
SHOW CREATE TABLE orders;

-- Check the sellers table structure
SHOW CREATE TABLE sellers;

-- Check columns and data types in order_items

DESCRIBE ecommerce_analytics.order_items;

-- Check the orders column details

DESCRIBE ecommerce_analytics.orders;

-- Create an index on order_id using a prefix

CREATE INDEX idx_orders_order_id
ON ecommerce_analytics.orders (order_id(50));

-- Index for matching order items with orders

CREATE INDEX idx_order_items_order_id
ON ecommerce_analytics.order_items (order_id(50));

-- Index for matching order items with sellers

CREATE INDEX idx_order_items_seller_id
ON ecommerce_analytics.order_items (seller_id(50));

-- Verify the orders index
SHOW INDEX FROM orders;

-- Check indexes on order_items

SHOW INDEX FROM order_items;
-- Seller performance by state

SELECT
    s.seller_state,
    COUNT(DISTINCT s.seller_id) AS total_sellers,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS product_revenue
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_state
ORDER BY product_revenue DESC;


-- Section 9: Shipping Analysis



-- 9.1 Average freight cost

SELECT
    ROUND(AVG(freight_value), 2) AS avg_freight,
    ROUND(MIN(freight_value), 2) AS min_freight,
    ROUND(MAX(freight_value), 2) AS max_freight
FROM order_items;


-- 9.2 Compare product price and freight cost

SELECT
    CASE
        WHEN price < 100 THEN 'Below 100'
        WHEN price < 500 THEN '100 to 499.99'
        ELSE '500 and above'
    END AS price_range,
    COUNT(*) AS total_items,
    ROUND(AVG(price), 2) AS avg_product_price,
    ROUND(AVG(freight_value), 2) AS avg_freight
FROM order_items
GROUP BY price_range
ORDER BY avg_product_price;


-- 9.3 Find the 10 orders with the highest freight charges

SELECT
    order_id,
    ROUND(SUM(freight_value), 2) AS total_freight
FROM order_items
GROUP BY order_id
ORDER BY total_freight DESC
LIMIT 10;



-- Section 10: Order Delivery Analysis


-- 10.1 Compare estimated and actual delivery time

SELECT
    ROUND(AVG(DATEDIFF(
        order_delivered_customer_date,
        order_purchase_timestamp
    )), 2) AS avg_delivery_days,
    ROUND(AVG(DATEDIFF(
        order_estimated_delivery_date,
        order_purchase_timestamp
    )), 2) AS avg_estimated_days
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;


-- 10.2 Count orders delivered late and on time

SELECT
    CASE
        WHEN order_delivered_customer_date >
             order_estimated_delivery_date
        THEN 'Late'
        ELSE 'On Time'
    END AS delivery_status,
    COUNT(*) AS total_orders
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
GROUP BY delivery_status;


-- 10.3 Find the 10 orders with the longest delivery time

SELECT
    order_id,
    DATEDIFF(
        order_delivered_customer_date,
        order_purchase_timestamp
    ) AS delivery_days,
    DATEDIFF(
        order_estimated_delivery_date,
        order_purchase_timestamp
    ) AS estimated_days
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
ORDER BY delivery_days DESC
LIMIT 10;



-- Section 15: Customer Retention Analysis



-- 15.1 Group customers by number of orders

SELECT
    order_summary.order_count,
    COUNT(*) AS total_customers
FROM (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
) AS order_summary
GROUP BY order_summary.order_count
ORDER BY order_summary.order_count;


-- 15.2 Compare one-time and repeat customers

SELECT
    CASE
        WHEN order_count = 1 THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS total_customers,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(DISTINCT customer_unique_id)
         FROM customers),
        2
    ) AS customer_percentage
FROM (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
) AS customer_orders
GROUP BY customer_type;

-- Section 16: Month-over-Month Sales Growth


SELECT
    monthly_sales.sales_month,
    monthly_sales.total_revenue,
    LAG(monthly_sales.total_revenue) OVER (
        ORDER BY monthly_sales.sales_month
    ) AS previous_month_revenue,
    ROUND(
        (
            monthly_sales.total_revenue -
            LAG(monthly_sales.total_revenue) OVER (
                ORDER BY monthly_sales.sales_month
            )
        ) * 100.0 /
        NULLIF(
            LAG(monthly_sales.total_revenue) OVER (
                ORDER BY monthly_sales.sales_month
            ),
            0
        ),
        2
    ) AS mom_growth_percentage
FROM (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
        ROUND(SUM(oi.price), 2) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
) AS monthly_sales
ORDER BY monthly_sales.sales_month;

-- Section 17: Customer Satisfaction vs. Delivery Delays



SELECT
    CASE
        WHEN o.order_delivered_customer_date >
             o.order_estimated_delivery_date
            THEN 'Late Delivery'
        ELSE 'On-Time or Early Delivery'
    END AS delivery_status,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(AVG(r.review_score), 2) AS average_review_score,
    COUNT(r.review_score) AS total_reviews
FROM orders o
LEFT JOIN order_reviews r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY delivery_status
ORDER BY average_review_score DESC;

-- Section 18: Average Order Value by Customer State



SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(
        SUM(oi.price) / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY average_order_value DESC;


-- Section 19: Sales by Day of Week



SELECT
    DAYNAME(o.order_purchase_timestamp) AS day_of_week,
    DAYOFWEEK(o.order_purchase_timestamp) AS day_number,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY
    DAYOFWEEK(o.order_purchase_timestamp),
    DAYNAME(o.order_purchase_timestamp)
ORDER BY day_number;



-- Section 20: Sales by Hour of Day



SELECT
    HOUR(o.order_purchase_timestamp) AS purchase_hour,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY HOUR(o.order_purchase_timestamp)
ORDER BY total_orders DESC;



-- Section 21: Top 10 Products by Revenue



SELECT
    p.product_id,
    COALESCE(
        ct.product_category_name_english,
        'Unknown Category'
    ) AS product_category,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.order_item_id) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY
    p.product_id,
    COALESCE(
        ct.product_category_name_english,
        'Unknown Category'
    )
ORDER BY total_revenue DESC
LIMIT 10;


-- Section 22: Seller Reliability Analysis



SELECT
    oi.seller_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(
        CASE
            WHEN o.order_delivered_customer_date >
                 o.order_estimated_delivery_date
            THEN 1
            ELSE 0
        END
    ) AS late_delivery_count,
    SUM(
        CASE
            WHEN o.order_delivered_customer_date <=
                 o.order_estimated_delivery_date
            THEN 1
            ELSE 0
        END
    ) AS on_time_delivery_count,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN o.order_delivered_customer_date >
                     o.order_estimated_delivery_date
                THEN 1
                ELSE 0
            END
        ) / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS late_delivery_percentage
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY oi.seller_id
HAVING COUNT(DISTINCT o.order_id) >= 10
ORDER BY late_delivery_percentage DESC;


-- Section 23: E-Commerce Business KPI Summary

USE ecommerce_analytics;

SELECT
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    ROUND(SUM(oi.price), 2) AS total_product_revenue,
    ROUND(
        SUM(oi.price) / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value,
    ROUND(AVG(r.review_score), 2) AS average_review_score
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
LEFT JOIN (
    SELECT
        order_id,
        AVG(review_score) AS review_score
    FROM order_reviews
    GROUP BY order_id
) r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered';