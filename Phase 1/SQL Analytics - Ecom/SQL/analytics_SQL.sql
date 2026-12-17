
CREATE TABLE ecommerce_raw (
    order_date DATE,
    order_time TIME,
    aging NUMERIC,
    customer_id BIGINT,
    gender VARCHAR(20),
    device_type VARCHAR(30),
    customer_login_type VARCHAR(30),
    product_category VARCHAR(100),
    product VARCHAR(150),
    sales NUMERIC(12,2),
    quantity NUMERIC(10,2),
    discount NUMERIC(5,2),
    profit NUMERIC(12,2),
    shipping_cost NUMERIC(12,2),
    order_priority VARCHAR(30),
    payment_method VARCHAR(50)
);


-- 1. Overall sales performance

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT customer_id) AS unique_customers,
    SUM(sales) AS total_revenue,
    SUM(profit) AS total_profit,
    SUM(quantity) AS total_quantity_sold,
    AVG(sales) AS average_record_sales,
    AVG(discount) AS average_discount,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date
FROM ecommerce_raw;


-- 2. Monthly sales and profit

SELECT
    DATE_TRUNC('month', order_date)::DATE AS sales_month,
    COUNT(*) AS total_records,
    SUM(sales) AS monthly_revenue,
    SUM(profit) AS monthly_profit,
    SUM(quantity) AS quantity_sold
FROM ecommerce_raw
GROUP BY sales_month
ORDER BY sales_month;


-- 3. Top 10 customers by spending

SELECT
    customer_id,
    COUNT(*) AS total_records,
    SUM(sales) AS total_spending,
    SUM(profit) AS total_profit,
    SUM(quantity) AS total_quantity
FROM ecommerce_raw
GROUP BY customer_id
ORDER BY total_spending DESC
LIMIT 10;


-- 4. Sales and profit by category

SELECT
    product_category,
    COUNT(*) AS total_records,
    SUM(quantity) AS total_quantity,
    SUM(sales) AS total_revenue,
    SUM(profit) AS total_profit,
    ROUND(
        SUM(profit) * 100.0 / NULLIF(SUM(sales), 0),
        2
    ) AS profit_margin_percentage
FROM ecommerce_raw
GROUP BY product_category
ORDER BY total_revenue DESC;


-- 5. Top 10 products by revenue

SELECT
    product,
    product_category,
    SUM(quantity) AS total_quantity_sold,
    SUM(sales) AS total_revenue,
    SUM(profit) AS total_profit,
    AVG(discount) AS average_discount
FROM ecommerce_raw
GROUP BY product, product_category
ORDER BY total_revenue DESC
LIMIT 10;


-- 6. Sales by payment method

SELECT
    payment_method,
    COUNT(*) AS total_records,
    SUM(sales) AS total_revenue,
    AVG(sales) AS average_record_sales
FROM ecommerce_raw
GROUP BY payment_method
ORDER BY total_revenue DESC;


-- 7. Discount impact on sales and profit

SELECT
    CASE
        WHEN discount = 0 THEN 'No Discount'
        WHEN discount <= 0.10 THEN 'Low Discount'
        WHEN discount <= 0.30 THEN 'Medium Discount'
        ELSE 'High Discount'
    END AS discount_category,
    COUNT(*) AS total_records,
    AVG(discount) AS average_discount,
    SUM(sales) AS total_revenue,
    SUM(profit) AS total_profit,
    ROUND(
        SUM(profit) * 100.0 / NULLIF(SUM(sales), 0),
        2
    ) AS profit_margin_percentage
FROM ecommerce_raw
GROUP BY discount_category
ORDER BY average_discount;


-- 8. Repeat purchase rate

WITH customer_purchases AS (
    SELECT
        customer_id,
        COUNT(DISTINCT (order_date, order_time)) AS purchase_occasions
    FROM ecommerce_raw
    WHERE customer_id IS NOT NULL
      AND order_date IS NOT NULL
      AND order_time IS NOT NULL
    GROUP BY customer_id
)

SELECT
    COUNT(*) AS total_customers,
    COUNT(*) FILTER (
        WHERE purchase_occasions > 1
    ) AS repeat_customers,
    COUNT(*) FILTER (
        WHERE purchase_occasions = 1
    ) AS one_time_customers,
    ROUND(
        COUNT(*) FILTER (WHERE purchase_occasions > 1)
        * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_purchase_rate_percentage
FROM customer_purchases;


-- 9. Top 3 products in each category

WITH product_sales AS (
    SELECT
        product_category,
        product,
        SUM(sales) AS total_revenue
    FROM ecommerce_raw
    GROUP BY product_category, product
),

ranked_products AS (
    SELECT
        product_category,
        product,
        total_revenue,
        RANK() OVER (
            PARTITION BY product_category
            ORDER BY total_revenue DESC
        ) AS product_rank
    FROM product_sales
)

SELECT *
FROM ranked_products
WHERE product_rank <= 3
ORDER BY product_category, product_rank;


-- 10. Customer segmentation based on spending

WITH customer_spending AS (
    SELECT
        customer_id,
        SUM(sales) AS total_spending
    FROM ecommerce_raw
    GROUP BY customer_id
),

customer_segments AS (
    SELECT
        customer_id,
        total_spending,
        CASE
            WHEN total_spending >= 800 THEN 'High Value'
            WHEN total_spending >= 300 THEN 'Medium Value'
            ELSE 'Low Value'
        END AS customer_segment
    FROM customer_spending
)

SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(AVG(total_spending), 2) AS average_spending,
    SUM(total_spending) AS segment_revenue
FROM customer_segments
GROUP BY customer_segment
ORDER BY segment_revenue DESC;


-- 11. Top 10 customers using DENSE_RANK()

WITH customer_spending AS (
    SELECT
        customer_id,
        SUM(sales) AS total_spending
    FROM ecommerce_raw
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
),

customer_ranking AS (
    SELECT
        customer_id,
        total_spending,
        DENSE_RANK() OVER (
            ORDER BY total_spending DESC
        ) AS spending_rank
    FROM customer_spending
)

SELECT
    customer_id,
    total_spending,
    spending_rank
FROM customer_ranking
ORDER BY spending_rank
LIMIT 10;
