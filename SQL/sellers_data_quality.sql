USE ecommerce_analytics;

CREATE TABLE sellers (
    seller_id VARCHAR(50),
    seller_zip_code_prefix VARCHAR(10),
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

LOAD DATA LOCAL INFILE
'D:/Ecommerce-Analytics/dataset/olist_sellers_dataset.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
);


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT seller_id) AS unique_sellers,
    SUM(seller_id IS NULL) AS missing_seller_ids
FROM sellers;

USE ecommerce_analytics;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT seller_id) AS unique_sellers,
    SUM(seller_id IS NULL OR TRIM(seller_id) = '') AS missing_seller_ids,
    SUM(seller_zip_code_prefix IS NULL OR TRIM(seller_zip_code_prefix) = '') AS missing_zip_codes,
    SUM(seller_city IS NULL OR TRIM(seller_city) = '') AS missing_cities,
    SUM(seller_state IS NULL OR TRIM(seller_state) = '') AS missing_states
FROM sellers;