-- 7. Top 3 Products in Each Category (Window: DENSE_RANK)

SELECT
    category_name,
    product_rank,
    product_id,
    units_sold,
    total_revenue
FROM (
    SELECT
        COALESCE(t.product_category_name_english, p.product_category_name, 'uncategorized') AS category_name,
        oi.product_id,
        COUNT(*) AS units_sold,
        ROUND(SUM(oi.price), 2) AS total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY COALESCE(t.product_category_name_english, p.product_category_name, 'uncategorized')
            ORDER BY SUM(oi.price) DESC
        ) AS product_rank
    FROM olist_order_items oi
    JOIN olist_orders o
        ON o.order_id = oi.order_id
    LEFT JOIN olist_products p
        ON p.product_id = oi.product_id
    LEFT JOIN olist_category_translation t
        ON t.product_category_name = p.product_category_name
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY category_name, oi.product_id
) ranked_products
WHERE product_rank <= 3
ORDER BY category_name, product_rank, product_id;
