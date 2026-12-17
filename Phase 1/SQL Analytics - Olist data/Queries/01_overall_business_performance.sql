-- 1. Overall Business Performance

SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.order_id) FILTER (WHERE o.order_status = 'delivered') AS delivered_orders,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue,
    ROUND(SUM(oi.price + oi.freight_value) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value,
    MIN(o.order_purchase_timestamp)::DATE AS first_order_date,
    MAX(o.order_purchase_timestamp)::DATE AS last_order_date
FROM olist_orders o
JOIN olist_customers c
    ON c.customer_id = o.customer_id
JOIN olist_order_items oi
    ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable');
