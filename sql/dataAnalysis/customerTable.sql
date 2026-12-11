/* 
SELECT
    customer_id,
    COUNT(*) AS occurrences
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1; 
*/

/*Check missing values in customers
SELECT
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(customer_unique_id IS NULL) AS missing_unique_id,
    SUM(customer_zipcode_prefix IS NULL) AS missing_zip_code,
    SUM(customer_city IS NULL) AS missing_city,
    SUM(customer_state IS NULL) AS missing_state
FROM customers;*/

/*-- Step 4: Check exact duplicate customer records
SELECT
    customer_id,
    customer_unique_id,
    COUNT(*) AS occurrences
FROM customers
GROUP BY
    customer_id,
    customer_unique_id
HAVING COUNT(*) > 1;*/

/* -- Step 5: Check customer ZIP code prefix lengths
SELECT
    LENGTH(customer_zipcode_prefix) AS zip_length,
    COUNT(*) AS total_records
FROM customers
GROUP BY LENGTH(customer_zipcode_prefix)
ORDER BY zip_length; */

/*-- Step 7: Check customer state codes
SELECT
    customer_state,
    COUNT(*) AS total_customers
FROM customers
GROUP BY customer_state
ORDER BY customer_state;*/

/*-- Step 8: Find all unique customer states
SELECT DISTINCT
    customer_state
FROM customers
ORDER BY customer_state;*/

/*-- Step 9: Count customers city-wise
SELECT
    customer_city,
    COUNT(*) AS total_customers
FROM customers
GROUP BY customer_city
ORDER BY total_customers DESC
LIMIT 10;*/

