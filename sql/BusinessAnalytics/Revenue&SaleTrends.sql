-- total gross product value does not contain profits
SELECT
    ROUND(SUM(price), 2) AS gross_item_value
FROM order_items;


-- revenue from delivered orders
-- order items has price and orders have the status.so we connect both by order id
SELECT 
ROUND(SUM(price),2) as delivered_revenue
FROM order_items as oi
JOIN orders as o ON 
oi.order_id = o.order_id
WHERE order_status = 'delivered';

-- revenue by order status
SELECT
    o.order_status,
    ROUND(SUM(oi.price), 2) AS revenue
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY o.order_status
ORDER BY revenue DESC;

-- Monthly Revenue and Sales Trends
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS monthly_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY order_month
ORDER BY order_month;



WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        ROUND(SUM(oi.price), 2) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY order_month
)


-- Month over month growth
SELECT
    order_month,
    revenue,
    LAG(revenue) OVER (ORDER BY order_month) AS previous_revenue
    FROM monthly_sales
ORDER BY order_month;

-- monthly revenue growth
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        ROUND(SUM(oi.price), 2) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY order_month
),
previous_sales AS (
    SELECT
        order_month,
        revenue,
        LAG(revenue) OVER (ORDER BY order_month) AS previous_revenue
    FROM monthly_sales
)
SELECT
    order_month,
    revenue,
    previous_revenue,
    ROUND(
        (revenue - previous_revenue) /
        NULLIF(previous_revenue, 0) * 100, 2
    ) AS growth_pct
FROM previous_sales
ORDER BY order_month;

-- average order value 
SELECT
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id), 2
    ) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';
