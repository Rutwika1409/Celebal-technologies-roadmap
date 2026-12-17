-- 9. 3rd Highest Order per Customer (CTE + ROW_NUMBER)

WITH ranked_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp::DATE AS order_date,
        ROUND(SUM(oi.price + oi.freight_value), 2) AS order_total,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY SUM(oi.price + oi.freight_value) DESC, o.order_purchase_timestamp DESC
        ) AS order_rank
    FROM olist_orders o
    JOIN olist_customers c
        ON c.customer_id = o.customer_id
    JOIN olist_order_items oi
        ON oi.order_id = o.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY c.customer_unique_id, o.order_id, o.order_purchase_timestamp
)
SELECT
    customer_unique_id,
    order_id,
    order_date,
    order_total,
    order_rank
FROM ranked_orders
WHERE order_rank = 3
ORDER BY order_total DESC;
