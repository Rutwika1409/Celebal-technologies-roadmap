-- 2. Sales Performance by Product Category

SELECT
    COALESCE(t.product_category_name_english, p.product_category_name, 'uncategorized') AS category_name,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS units_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_item_price
FROM olist_order_items oi
JOIN olist_orders o
    ON o.order_id = oi.order_id
LEFT JOIN olist_products p
    ON p.product_id = oi.product_id
LEFT JOIN olist_category_translation t
    ON t.product_category_name = p.product_category_name
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY category_name
ORDER BY total_revenue DESC;
