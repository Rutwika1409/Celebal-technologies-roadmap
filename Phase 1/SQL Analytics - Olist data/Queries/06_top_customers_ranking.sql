-- 6. Top 10 Customers by Lifetime Spend (Window: RANK)

SELECT
    RANK() OVER (ORDER BY SUM(oi.price + oi.freight_value) DESC) AS customer_rank,
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_spent,
    CASE
        WHEN SUM(oi.price + oi.freight_value) >= 5000 THEN 'VIP'
        WHEN SUM(oi.price + oi.freight_value) >= 1000 THEN 'High Value'
        ELSE 'Standard'
    END AS customer_tier
FROM olist_orders o
JOIN olist_customers c
    ON c.customer_id = o.customer_id
JOIN olist_order_items oi
    ON oi.order_id = o.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY c.customer_unique_id
ORDER BY customer_rank
LIMIT 10;
