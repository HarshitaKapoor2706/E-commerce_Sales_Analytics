-- check duplicates
SELECT
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state,
    COUNT(*) AS occurrences
FROM geolocation
GROUP BY
    geolocation_zip_code_prefix,
    geolocation_lat,
    geolocation_lng,
    geolocation_city,
    geolocation_state
HAVING COUNT(*) > 1
LIMIT 10;

-- check null
SELECT
    SUM(geolocation_zip_code_prefix IS NULL) AS missing_zip,
    SUM(geolocation_lat IS NULL) AS missing_latitude,
    SUM(geolocation_lng IS NULL) AS missing_longitude,
    SUM(geolocation_city IS NULL) AS missing_city,
    SUM(geolocation_state IS NULL) AS missing_state
FROM geolocation;

-- check longitude and latitude 
SELECT
    SUM(geolocation_lat < -90 OR geolocation_lat > 90) AS invalid_latitude,
    SUM(geolocation_lng < -180 OR geolocation_lng > 180) AS invalid_longitude
FROM geolocation;

-- check zipcode length
SELECT
    MIN(LENGTH(geolocation_zip_code_prefix)) AS min_zip_length,
    MAX(LENGTH(geolocation_zip_code_prefix)) AS max_zip_length,
    SUM(LENGTH(geolocation_zip_code_prefix) != 5) AS invalid_zip_codes
FROM geolocation;

SELECT
    geolocation_state,
    COUNT(*) AS total_records
FROM geolocation
GROUP BY geolocation_state
ORDER BY total_records DESC;



SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT geolocation_zip_code_prefix) AS unique_zip_codes,
    COUNT(DISTINCT geolocation_city) AS unique_cities,
    COUNT(DISTINCT geolocation_state) AS unique_states
FROM geolocation;


-- relationship between geolocation adn customers
SELECT
    COUNT(*) AS unmatched_customer_locations
FROM customers c
LEFT JOIN geolocation g
ON c.customer_zipcode_prefix = g.geolocation_zip_code_prefix
WHERE g.geolocation_zip_code_prefix IS NULL;