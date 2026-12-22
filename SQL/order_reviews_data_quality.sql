use ecommerce_analytics;

USE ecommerce_analytics;

CREATE TABLE order_reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME
);


LOAD DATA LOCAL INFILE
'D:/Ecommerce-Analytics/dataset/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
);

SELECT COUNT(*) AS total_reviews
FROM order_reviews;

select *from order_reviews ;



SELECT
    COUNT(*) AS total_rows,
    COUNT(review_id) AS valid_review_ids,
    COUNT(DISTINCT review_id) AS unique_review_ids
FROM order_reviews;


update  order_reviews
set review_comment_title="N/A"
where review_comment_title="";
rollback;

SELECT
    review_id,
    COUNT(*) AS occurrences
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC
LIMIT 10;

SELECT COUNT(*) AS duplicate_review_ids
FROM (
    SELECT review_id
    FROM order_reviews
    GROUP BY review_id
    HAVING COUNT(*) > 1
) AS duplicates;


SELECT
    review_id,
    order_id,
    review_score,
    COUNT(*) AS occurrences
FROM order_reviews
GROUP BY
    review_id,
    order_id,
    review_score
HAVING COUNT(*) > 1
LIMIT 10;

SELECT *
FROM order_reviews
WHERE review_id IN (
    SELECT review_id
    FROM (
        SELECT review_id
        FROM order_reviews
        GROUP BY review_id
        HAVING COUNT(*) > 1
    ) AS duplicate_ids
)
LIMIT 20;

SELECT
    review_id,
    COUNT(*) AS occurrences,
    COUNT(DISTINCT order_id) AS different_orders,
    COUNT(DISTINCT review_score) AS different_scores
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
LIMIT 10;

SELECT
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
FROM order_reviews
WHERE review_id = '00130cbe1f9d422698c812ed8ded1919';


SELECT
    COUNT(*) AS total_rows,
    SUM(review_id IS NULL OR TRIM(review_id) = '') AS missing_review_id,
    SUM(order_id IS NULL OR TRIM(order_id) = '') AS missing_order_id,
    SUM(review_score IS NULL) AS missing_review_score,
    SUM(review_score < 1 OR review_score > 5) AS invalid_review_score,
    SUM(review_comment_title IS NULL OR TRIM(review_comment_title) = '') AS missing_titles,
    SUM(review_comment_message IS NULL OR TRIM(review_comment_message) = '') AS missing_messages
FROM order_reviews;