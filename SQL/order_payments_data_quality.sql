USE ecommerce_analytics;

CREATE TABLE order_payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(50),
    payment_installments INT,
    payment_value DECIMAL(10,2)
);


LOAD DATA LOCAL INFILE
'D:/Ecommerce-Analytics/dataset/olist_order_payments_dataset.csv'
INTO TABLE order_payments
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
);

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(payment_value IS NULL) AS missing_payment_values
FROM order_payments;


SELECT
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_ids,
    SUM(payment_type IS NULL OR TRIM(payment_type) = '') AS missing_payment_types,
    SUM(payment_sequential IS NULL) AS missing_sequential,
    SUM(payment_installments IS NULL) AS missing_installments,
    SUM(payment_value < 0) AS negative_payments,
    SUM(payment_value = 0) AS zero_payments
FROM order_payments;


SELECT
    order_id,
    payment_sequential,
    payment_type,
    payment_installments,
    payment_value
FROM order_payments
WHERE payment_value = 0;