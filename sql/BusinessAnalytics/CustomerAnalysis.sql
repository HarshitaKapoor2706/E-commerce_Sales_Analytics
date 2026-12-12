SELECT
    CASE
        WHEN o.order_delivered_customer_date >
             o.order_estimated_delivery_date
        THEN 'Late Delivery'
        ELSE 'On-time Delivery'
    END AS delivery_status,

    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(AVG(r.review_score), 2) AS avg_rating
    
FROM orders o
JOIN order_reviews r
    ON o.order_id = r.order_id

WHERE o.order_status = 'delivered'
AND o.order_delivered_customer_date IS NOT NULL
AND o.order_estimated_delivery_date IS NOT NULL
AND o.order_delivered_customer_date >= o.order_purchase_timestamp

GROUP BY delivery_status;



/*
1. CASE WHEN
Ye programming ke if-else ki tarah kaam karta hai.
- Actual delivery date estimated date se greater hai → Late Delivery.
- Otherwise → On-time Delivery.

2. COUNT(DISTINCT o.order_id)
Dono delivery categories mein kitne unique reviewed orders hain.

3. AVG(r.review_score)
Har delivery category ki average review rating calculate karega.

4. JOIN
Orders table mein delivery information hai, lekin customer ratings order_reviews table mein hain. Isliye order_id ke through connect karenge.

5. GROUP BY delivery_status
Late aur on-time deliveries ki calculations separately karega.
Expected output (example)
delivery_status	total_orders	avg_rating
On-time Delivery	88,000	4.35
Late Delivery	8,000	2.65

*/