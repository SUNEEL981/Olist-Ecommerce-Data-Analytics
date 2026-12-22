use ecommerce_analytics;

CREATE TABLE customers (
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(100),
    customer_state CHAR(2)
);


LOAD DATA LOCAL INFILE
'D:/Ecommerce-Analytics/dataset/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
);

SELECT COUNT(*) AS total_customers
FROM customers;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(*) - COUNT(DISTINCT customer_id) AS duplicate_customer_ids
FROM customers;

SELECT
    SUM(customer_id IS NULL OR TRIM(customer_id) = '') AS missing_customer_id,
    SUM(customer_unique_id IS NULL OR TRIM(customer_unique_id) = '') AS missing_unique_id,
    SUM(customer_city IS NULL OR TRIM(customer_city) = '') AS missing_city,
    SUM(customer_state IS NULL OR TRIM(customer_state) = '') AS missing_state
FROM customers;

SELECT
    customer_state,
    COUNT(*) AS total_customers
FROM customers
GROUP BY customer_state
ORDER BY total_customers DESC;

SELECT
    customer_unique_id,
    COUNT(*) AS record_count
FROM customers
GROUP BY customer_unique_id
HAVING COUNT(*) > 1
ORDER BY record_count DESC
LIMIT 10;


SELECT
    COUNT(*) AS customer_records,
    COUNT(DISTINCT customer_id) AS unique_customer_ids,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;