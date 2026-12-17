-- 5. Monthly Revenue, MoM & YoY Growth (Window: LAG)

SELECT
    sales_month,
    total_orders,
    monthly_revenue,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue, 1) OVER (ORDER BY sales_month)) * 100.0
        / NULLIF(LAG(monthly_revenue, 1) OVER (ORDER BY sales_month), 0),
        2
    ) AS mom_growth_pct,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue, 12) OVER (ORDER BY sales_month)) * 100.0
        / NULLIF(LAG(monthly_revenue, 12) OVER (ORDER BY sales_month), 0),
        2
    ) AS yoy_growth_pct
FROM (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS sales_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROUND(SUM(oi.price + oi.freight_value), 2) AS monthly_revenue
    FROM olist_orders o
    JOIN olist_order_items oi
        ON oi.order_id = o.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
      AND o.order_purchase_timestamp >= TIMESTAMP '2017-01-01'
    GROUP BY sales_month
) monthly
ORDER BY sales_month;
