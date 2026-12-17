-- 8. Repeat Purchase Rate & Customer Segments (Window: SUM OVER)

SELECT
    customer_segment,
    COUNT(*) AS customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS customer_pct,
    ROUND(SUM(total_spent), 2) AS total_revenue,
    ROUND(SUM(total_spent) * 100.0 / SUM(SUM(total_spent)) OVER (), 2) AS revenue_pct
FROM (
    SELECT
        c.customer_unique_id,
        SUM(oi.price + oi.freight_value) AS total_spent,
        CASE
            WHEN COUNT(DISTINCT o.order_id) = 1 THEN '1 Order (One-Time)'
            WHEN COUNT(DISTINCT o.order_id) = 2 THEN '2 Orders (Repeat)'
            ELSE '3+ Orders (Loyal)'
        END AS customer_segment
    FROM olist_orders o
    JOIN olist_customers c
        ON c.customer_id = o.customer_id
    JOIN olist_order_items oi
        ON oi.order_id = o.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY c.customer_unique_id
) customer_summary
GROUP BY customer_segment
ORDER BY customer_segment;
