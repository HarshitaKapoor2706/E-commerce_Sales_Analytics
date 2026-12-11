USE ecommerce_analytics; -- Replace with your actual database name if different

ALTER TABLE orders
ADD CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id);

ALTER TABLE order_items
ADD CONSTRAINT fk_items_order FOREIGN KEY (order_id) REFERENCES orders(order_id),
ADD CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES products(product_id),
ADD CONSTRAINT fk_items_seller FOREIGN KEY (seller_id) REFERENCES sellers(seller_id);

ALTER TABLE order_payments
ADD CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders(order_id);

ALTER TABLE order_reviews
ADD CONSTRAINT fk_reviews_order FOREIGN KEY (order_id) REFERENCES orders(order_id);


-- vw_sales_master
CREATE OR REPLACE VIEW vw_sales_master AS
SELECT 
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    oi.order_item_id,
    oi.price,
    oi.freight_value,
    (oi.price + oi.freight_value) AS total_item_value,
    COALESCE(t.product_category_name_english, p.product_category_name, 'uncategorized') AS category_english,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    s.seller_id,
    s.seller_city,
    s.seller_state
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN customers c ON o.customer_id = c.customer_id
JOIN sellers s ON oi.seller_id = s.seller_id
LEFT JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name;

SELECT * FROM vw_sales_master LIMIT 10;