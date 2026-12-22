USE ecommerce_analytics;

CREATE TABLE geolocation (
    geolocation_zip_code_prefix VARCHAR(10),
    geolocation_lat DECIMAL(10,7),
    geolocation_lng DECIMAL(10,7),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);


LOAD DATA LOCAL INFILE
'D:/Ecommerce-Analytics/dataset/olist_geolocation_dataset.csv'
INTO TABLE geolocation
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
);


SELECT
    COUNT(*) AS total_rows,
    COUNT(geolocation_zip_code_prefix) AS valid_zip_codes,
    SUM(geolocation_lat IS NULL) AS missing_latitude,
    SUM(geolocation_lng IS NULL) AS missing_longitude
FROM geolocation;


USE ecommerce_analytics;

SELECT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng
FROM geolocation
LIMIT 10;


SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT geolocation_zip_code_prefix) AS unique_zip_codes,
    COUNT(*) - COUNT(DISTINCT geolocation_zip_code_prefix)
        AS extra_zip_code_rows
FROM geolocation;


SELECT
    geolocation_zip_code_prefix,
    COUNT(*) AS location_records
FROM geolocation
GROUP BY geolocation_zip_code_prefix
HAVING COUNT(*) > 1
ORDER BY location_records DESC
LIMIT 10;

CREATE TABLE geolocation_summary AS
SELECT
    geolocation_zip_code_prefix,
    ROUND(AVG(geolocation_lat), 7) AS avg_latitude,
    ROUND(AVG(geolocation_lng), 7) AS avg_longitude,
    COUNT(*) AS location_records
FROM geolocation
GROUP BY geolocation_zip_code_prefix;

SELECT COUNT(*) AS summary_rows
FROM geolocation_summary;