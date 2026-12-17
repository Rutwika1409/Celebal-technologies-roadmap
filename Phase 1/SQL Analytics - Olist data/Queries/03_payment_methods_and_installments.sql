-- 3. Sales by Payment Method and Installment Tier

SELECT
    op.payment_type,
    CASE
        WHEN op.payment_type <> 'credit_card' THEN 'Non-Credit'
        WHEN op.payment_installments <= 1 THEN '1x Full'
        WHEN op.payment_installments <= 6 THEN '2-6x'
        ELSE '7+ Installments'
    END AS installment_tier,
    COUNT(DISTINCT op.order_id) AS total_orders,
    ROUND(SUM(op.payment_value), 2) AS total_payment,
    ROUND(AVG(op.payment_value), 2) AS avg_payment
FROM olist_order_payments op
JOIN olist_orders o
    ON o.order_id = op.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND op.payment_type <> 'not_defined'
GROUP BY op.payment_type, installment_tier
ORDER BY total_payment DESC;
