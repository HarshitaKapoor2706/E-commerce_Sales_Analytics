SELECT
    COUNT(*) AS total_orders,
    ROUND(AVG(DATEDIFF(
        order_delivered_customer_date,
        order_purchase_timestamp
    )), 2) AS avg_delivery_days,

    SUM(order_delivered_customer_date >
        order_estimated_delivery_date) AS late_orders,

    ROUND(
        SUM(order_delivered_customer_date >
            order_estimated_delivery_date) * 100.0
        / COUNT(*), 2
    ) AS late_delivery_percentage

FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL
AND order_estimated_delivery_date IS NOT NULL
AND order_purchase_timestamp IS NOT NULL
AND order_delivered_customer_date >= order_purchase_timestamp;