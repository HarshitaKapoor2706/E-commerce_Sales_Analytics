/*-- check any missing value -- 
SELECT
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(order_item_id IS NULL) AS missing_item_id,
    SUM(product_id IS NULL) AS missing_product_id,
    SUM(seller_id IS NULL) AS missing_seller_id,
    SUM(shipping_limit_date IS NULL) AS missing_shipping_date,
    SUM(price IS NULL) AS missing_price,
    SUM(freight_value IS NULL) AS missing_freight_value
FROM order_items;*/

 -- checking if any shipping charges or prices are below 0 or 0
SELECT
    COUNT(*) AS total_records,
    SUM(price < 0) AS negative_prices,
    SUM(price = 0) AS zero_prices,
    SUM(freight_value < 0) AS negative_freight,
    SUM(freight_value = 0) AS zero_freight
FROM order_items; 

SELECT
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price,
    AVG(price) AS average_price,
    MIN(freight_value) AS minimum_freight,
    MAX(freight_value) AS maximum_freight
FROM order_items;
 
/* - COUNT(DISTINCT order_id) counts unique orders.
- COUNT(*) counts all individual product entries.
- Dividing total items by total orders gives the average number of items per order.
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(COUNT(*) * 1.0 / COUNT(DISTINCT order_id), 2) AS avg_items_per_order
FROM order_items;*/

-- // check if every productid of order_item table is there in product table
SELECT COUNT(*)
FROM order_items as oa
LEFT JOIN products as pd
ON oa.product_id = pd.product_id
WHERE pd.product_id IS NULL;

-- // check every seller id is there in sellers seller id 
SELECT COUNT(*)
FROM order_items AS oi
LEFT JOIN 
sellers as sl
ON oi.seller_id = sl.seller_id
WHERE sl.seller_id = NULL;