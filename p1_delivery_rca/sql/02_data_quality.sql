-- Can we trust the data before we investigate? Each row is one rule and how many records break it.
SELECT 'Delivered status but no delivery date' AS check_name, count(*) AS bad_rows
FROM olist.orders WHERE order_status = 'delivered' AND order_delivered_customer_date IS NULL
UNION ALL SELECT 'Delivered status but no approval date', count(*)
FROM olist.orders WHERE order_status = 'delivered' AND order_approved_at IS NULL
UNION ALL SELECT 'Handed to carrier before approval', count(*)
FROM olist.orders WHERE order_delivered_carrier_date < order_approved_at
UNION ALL SELECT 'Delivered before carrier received it', count(*)
FROM olist.orders WHERE order_delivered_customer_date < order_delivered_carrier_date
UNION ALL SELECT 'Cancelled but has a delivery date', count(*)
FROM olist.orders WHERE order_status = 'canceled' AND order_delivered_customer_date IS NOT NULL
UNION ALL SELECT 'Order with no items', count(*)
FROM olist.orders o LEFT JOIN olist.order_items i USING (order_id) WHERE i.order_id IS NULL
UNION ALL SELECT 'Order with more than one review', count(*)
FROM (SELECT order_id FROM olist.reviews GROUP BY order_id HAVING count(*) > 1)
UNION ALL SELECT 'Duplicate order_id', count(*)
FROM (SELECT order_id FROM olist.orders GROUP BY order_id HAVING count(*) > 1)
ORDER BY bad_rows DESC;
