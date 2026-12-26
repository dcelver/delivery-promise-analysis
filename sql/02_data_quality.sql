-- 02_data_quality.sql
-- Checks that shaped the modelling decisions in 03_star_schema.sql.

SELECT 'Duplicate order_id in orders' AS check_name,
       COUNT(*) - COUNT(DISTINCT order_id) AS rows_affected,
       'None expected' AS handling
FROM raw_orders
UNION ALL
SELECT 'Orders with more than one review', COUNT(*), 'Keep the most recent answer'
FROM (SELECT order_id FROM raw_reviews GROUP BY order_id HAVING COUNT(*) > 1)
UNION ALL
SELECT 'Orders without a review', COUNT(*), 'Keep the order, score stays NULL'
FROM raw_orders AS o
WHERE NOT EXISTS (SELECT 1 FROM raw_reviews AS r WHERE r.order_id = o.order_id)
UNION ALL
SELECT 'Orders not in delivered status', COUNT(*), 'Exclude'
FROM raw_orders WHERE order_status <> 'delivered'
UNION ALL
SELECT 'Delivered status but no delivery date', COUNT(*), 'Exclude'
FROM raw_orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NULL
UNION ALL
SELECT 'Orders outside Jan 2017 to Aug 2018', COUNT(*), 'Exclude, months are incomplete'
FROM raw_orders
WHERE order_purchase_timestamp < '2017-01-01' OR order_purchase_timestamp >= '2018-09-01'
UNION ALL
SELECT 'Carrier pickup recorded before purchase', COUNT(*), 'Handling time set to NULL'
FROM raw_orders WHERE order_delivered_carrier_date < order_purchase_timestamp
UNION ALL
SELECT 'Products without a category', COUNT(*), 'Label as unknown'
FROM raw_products WHERE product_category_name IS NULL;
