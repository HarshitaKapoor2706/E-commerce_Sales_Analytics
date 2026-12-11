/*-- Step 1: Check duplicate order IDs
SELECT
    order_id,
    COUNT(*) AS occurrences
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;*/

/*-- Step 2: Check NULL values in orders
SELECT
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(order_status IS NULL) AS missing_order_status,
    SUM(order_purchase_timestamp IS NULL) AS missing_purchase_date,
    SUM(order_approved_at IS NULL) AS missing_approval_date,
    SUM(order_delivered_carrier_date IS NULL) AS missing_carrier_date,
    SUM(order_delivered_customer_date IS NULL) AS missing_delivery_date,
    SUM(order_estimated_delivery_date IS NULL) AS missing_estimated_date
FROM orders;*/

-- Step 2A: Investigate missing dates by order status

/*SELECT
    order_status,
    COUNT(*) AS total_orders,
    SUM(order_approved_at IS NULL) AS missing_approval,
    SUM(order_delivered_carrier_date IS NULL) AS missing_carrier_date,
    SUM(order_delivered_customer_date IS NULL) AS missing_delivery
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;*/
/*
SELECT
    order_id,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date
FROM orders
WHERE order_status = 'delivered'
AND (
    order_approved_at IS NULL
    OR order_delivered_carrier_date IS NULL
    OR order_delivered_customer_date IS NULL
);*/
/*
SELECT COUNT(*) AS invalid_date_records
FROM orders
WHERE
    (order_approved_at IS NOT NULL
     AND order_approved_at < order_purchase_timestamp)

 OR (order_delivered_carrier_date IS NOT NULL
     AND order_approved_at IS NOT NULL
     AND order_delivered_carrier_date < order_approved_at)

 OR (order_delivered_customer_date IS NOT NULL
     AND order_delivered_carrier_date IS NOT NULL
     AND order_delivered_customer_date < order_delivered_carrier_date)

 OR (order_delivered_customer_date IS NOT NULL
     AND order_delivered_customer_date < order_purchase_timestamp);*/
    /* SELECT
    SUM(order_approved_at < order_purchase_timestamp) AS approval_before_purchase,

    SUM(order_delivered_carrier_date < order_approved_at) AS carrier_before_approval,

    SUM(order_delivered_customer_date < order_delivered_carrier_date) AS delivery_before_carrier,

    SUM(order_delivered_customer_date < order_purchase_timestamp) AS delivery_before_purchase

FROM orders; */
/*SELECT
    order_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at
FROM orders
WHERE order_approved_at < order_purchase_timestamp
LIMIT 10;
SELECT
    COUNT(*) AS total_matching_orders
FROM orders
WHERE order_approved_at < order_purchase_timestamp;

-- Step 3: Check order status distribution
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;*/

-- late orders checking
SELECT
    COUNT(*) AS late_delivered_orders
FROM orders
WHERE order_delivered_customer_date IS NOT NULL
AND order_estimated_delivery_date IS NOT NULL
AND order_delivered_customer_date > order_estimated_delivery_date;

SELECT
    COUNT(*) AS total_delivered_orders,
    SUM(order_delivered_customer_date > order_estimated_delivery_date) AS late_orders,
    ROUND(
        SUM(order_delivered_customer_date > order_estimated_delivery_date)
        * 100.0 / COUNT(*), 2
    ) AS late_delivery_percentage
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
AND order_estimated_delivery_date IS NOT NULL;

SELECT COUNT(*) AS unmatched_customer_orders
FROM orders o
LEFT JOIN customers c
ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;