-- 10. Monthly Customer Cohort Retention (CTEs)

WITH customer_orders AS (
    SELECT DISTINCT
        c.customer_unique_id,
        DATE_TRUNC('month', o.order_purchase_timestamp)::DATE AS order_month
    FROM olist_orders o
    JOIN olist_customers c
        ON c.customer_id = o.customer_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
      AND o.order_purchase_timestamp >= TIMESTAMP '2017-01-01'
),
cohorts AS (
    SELECT
        customer_unique_id,
        MIN(order_month) AS cohort_month
    FROM customer_orders
    GROUP BY customer_unique_id
)
SELECT
    ch.cohort_month,
    (EXTRACT(YEAR FROM AGE(co.order_month, ch.cohort_month))::INT * 12
     + EXTRACT(MONTH FROM AGE(co.order_month, ch.cohort_month))::INT) AS month_number,
    COUNT(DISTINCT co.customer_unique_id) AS retained_customers,
    ROUND(
        COUNT(DISTINCT co.customer_unique_id) * 100.0
        / FIRST_VALUE(COUNT(DISTINCT co.customer_unique_id)) OVER (
            PARTITION BY ch.cohort_month
            ORDER BY (EXTRACT(YEAR FROM AGE(co.order_month, ch.cohort_month))::INT * 12
                      + EXTRACT(MONTH FROM AGE(co.order_month, ch.cohort_month))::INT)
        ),
        2
    ) AS retention_pct
FROM cohorts ch
JOIN customer_orders co
    ON co.customer_unique_id = ch.customer_unique_id
WHERE (EXTRACT(YEAR FROM AGE(co.order_month, ch.cohort_month))::INT * 12
       + EXTRACT(MONTH FROM AGE(co.order_month, ch.cohort_month))::INT) BETWEEN 0 AND 12
GROUP BY ch.cohort_month, month_number
ORDER BY ch.cohort_month, month_number;
