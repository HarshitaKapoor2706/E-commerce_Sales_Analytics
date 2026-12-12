-- check the gross item sale not profit
SELECT
    ROUND(SUM(price), 2) AS total_revenue
FROM order_items;

-- revenue from items where order status is delivered
SELECT
    ROUND(SUM(oi.price), 2) AS delivered_revenue
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';


SELECT
    o.order_status,
    ROUND(SUM(oi.price), 2) AS revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY o.order_status
ORDER BY revenue DESC;


-- monthly revenue
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    ROUND(SUM(oi.price), 2) AS monthly_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY order_month
ORDER BY order_month;

WITH monthly_sales AS (
    SELECT 
        DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS sales_month,
        COUNT(DISTINCT order_id) AS total_orders,
        ROUND(SUM(price), 2) AS revenue
    FROM vw_sales_master
    WHERE order_status = 'delivered'
    GROUP BY sales_month
)
SELECT 
    sales_month,
    total_orders,
    revenue,
    LAG(revenue) OVER (ORDER BY sales_month) AS prev_month_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY sales_month)) / 
        NULLIF(LAG(revenue) OVER (ORDER BY sales_month), 0) * 100, 2
    ) AS mom_growth_pct
FROM monthly_sales
ORDER BY sales_month;


-- top 3 Sellers in Each Product Category
WITH seller_category_sales AS (
    SELECT 
        category_english,
        seller_id,
        seller_city,
        COUNT(DISTINCT order_id) AS orders_fulfilled,
        ROUND(SUM(price), 2) AS total_revenue
    FROM vw_sales_master
    WHERE order_status = 'delivered'
    GROUP BY category_english, seller_id, seller_city
),
ranked_sellers AS (
    SELECT 
        *,
        DENSE_RANK() OVER (PARTITION BY category_english ORDER BY total_revenue DESC) AS seller_rank
    FROM seller_category_sales
)
SELECT * 
FROM ranked_sellers 
WHERE seller_rank <= 3
ORDER BY category_english, seller_rank;


-- customers inactive for 6+months
WITH dataset_end AS (
    SELECT MAX(order_purchase_timestamp) AS max_date FROM orders
),
customer_activity AS (
    SELECT 
        customer_unique_id,
        MAX(customer_city) AS city,
        MAX(customer_state) AS state,
        COUNT(DISTINCT order_id) AS total_orders,
        ROUND(SUM(price), 2) AS lifetime_spend,
        MAX(order_purchase_timestamp) AS last_order_date
    FROM vw_sales_master
    WHERE order_status = 'delivered'
    GROUP BY customer_unique_id
)
SELECT 
    ca.*,
    DATEDIFF(de.max_date, ca.last_order_date) AS days_since_last_order
FROM customer_activity ca
CROSS JOIN dataset_end de
WHERE DATEDIFF(de.max_date, ca.last_order_date) > 180
ORDER BY lifetime_spend DESC;