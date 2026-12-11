-- check duplicate seller results
SELECT
    seller_id,
    COUNT(*) AS occurrences
FROM sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;

-- check null values 
SELECT
    SUM(seller_id IS NULL) AS missing_seller_id,
    SUM(seller_zip_code_prefix IS NULL) AS missing_zip,
    SUM(seller_city IS NULL) AS missing_city,
    SUM(seller_state IS NULL) AS missing_state
FROM sellers;

-- check zipcode length (brazilian zipcode contains 5 values)
SELECT
    MIN(LENGTH(seller_zip_code_prefix)) AS min_zip_length,
    MAX(LENGTH(seller_zip_code_prefix)) AS max_zip_length,
    SUM(LENGTH(seller_zip_code_prefix) != 5) AS invalid_zip_codes
FROM sellers;

-- checking the invalid codes
SELECT
    seller_zip_code_prefix,
    LENGTH(seller_zip_code_prefix) AS zip_length
FROM sellers
WHERE LENGTH(seller_zip_code_prefix) != 5
LIMIT 10;

-- seller distribution by state 
SELECT 
 seller_state , COUNT(*) FROM sellers
GROUP BY seller_state
ORDER BY COUNT(*) DESC;

-- seller distribution by city
SELECT 
 seller_city , COUNT(*) FROM sellers
GROUP BY seller_city
ORDER BY COUNT(*) DESC;

-- uniqueness of zipcode
SELECT 
COUNT(*) as total_sellers
COUNT(distinct seller_zip_code_prefix ) AS unique_zipcodes 
FROM sellers;