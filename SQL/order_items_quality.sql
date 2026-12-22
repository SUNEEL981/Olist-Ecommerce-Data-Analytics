
USE ecommerce_analytics;

SHOW GLOBAL VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE
'D:/Ecommerce-Analytics/dataset/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
);

SELECT COUNT(*) AS total_rows
FROM order_items;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id,order_item_id) AS unique_items
FROM order_items;
