# Olist E-Commerce SQL Analytics Notes

SQL analytics in PostgreSQL using the Olist Brazilian E-Commerce dataset (9 CSV tables loaded into the ecommerce_sales database).

## Folder Structure

- Database/ - raw Olist CSV files (orders, order items, customers, payments, reviews, products, sellers, geolocation, category translation)
- Queries/ - table creation script (create_table.sql), index script (00_create_indexes.sql), and 10 analysis queries ordered from basic to advanced
- Results/ - CSV outputs exported from running each query

## What I Learned About the Data

Before writing the queries, I ran into a few important details about how the Olist tables work:

1. customer_id vs customer_unique_id: In olist_orders, customer_id is generated separately for every single order. To track repeat buyers, top spending customers, and cohort retention, I had to join olist_customers and group by customer_unique_id instead.
2. Canceled and unavailable orders: Not every order in olist_orders was completed, so sales and revenue queries filter out canceled and unavailable orders.
3. Missing category translations: Some products have no category or a category missing from olist_category_translation, so using LEFT JOIN and COALESCE keeps those products instead of dropping them.


## SQL Concepts Practiced (Queries 01 to 10)

### 1 to 4: Basic Aggregations, Joins, and CASE Statements

- 01_overall_business_performance.sql: Practiced COUNT(DISTINCT ...), FILTER (WHERE ...), SUM, and basic date range checks (MIN and MAX) to get an overall snapshot of orders, unique customers, total revenue, and average order value.
- 02_category_sales_performance.sql: Practiced joining multiple tables (order items, orders, products, and category translations) with LEFT JOIN and COALESCE, then grouping by category.
- 03_payment_methods_and_installments.sql: Used CASE statements to bucket credit card installments (1x Full, 2-6x, 7+ Installments) and compare average payment values.
- 04_delivery_sla_and_review_impact.sql: Compared delivered date against estimated delivery date using CASE and date subtraction to see how late deliveries affect review scores.

### 5 to 8: Window Functions 

- 05_monthly_yoy_revenue_growth.sql: Used DATE_TRUNC to group sales by month, then used LAG(..., 1) for Month-over-Month (MoM) growth and LAG(..., 12) for Year-over-Year (YoY) growth. Filtering from 2017-01-01 onward keeps the monthly series continuous so LAG(12) lines up with the same month last year.
- 06_top_customers_ranking.sql: Used RANK() OVER (ORDER BY ...) directly on a GROUP BY query to find the top 10 spending customers and label them into spending tiers.
- 07_top_products_per_category.sql: Used DENSE_RANK() OVER (PARTITION BY category_name ORDER BY ...) inside a subquery to pull the top 3 revenue-generating products within each category.
- 08_repeat_purchase_rate_and_segments.sql: Used SUM() OVER () on aggregated customer segments to calculate each segment's percentage share of total customers and total revenue in the same query.

### 9 to 10: CTEs (Common Table Expressions)

- 09_third_highest_order_per_customer.sql: Used a CTE (WITH ranked_orders AS (...)) and ROW_NUMBER() partitioned by customer_unique_id to rank each customer's orders by value and filter to their 3rd highest order (order_rank = 3).
- 10_monthly_cohort_retention.sql: Used two CTEs to find each customer's first purchase month (cohort_month), calculate how many months later they bought again using AGE(), and compute retention percentages using FIRST_VALUE() over each cohort.

## Main Findings from the Dataset

- Overall scale: Across valid orders (Sep 2016 to Sep 2018), there were 98,199 valid orders from 94,983 unique customers, generating about 15.74M in total revenue with an average order value of 160.24.
- Delivery impact: On-time/early deliveries averaged 10.8 days and a 4.29 review score, while late deliveries averaged 31.5 days and dropped to a 2.57 review score.
- Installments drive bigger purchases: Credit card orders with 7+ installments had a much higher average payment (332.22) than 1x full credit card payments (95.78).
- Seasonality and growth: Monthly revenue peaked in November 2017 (Black Friday) and grew strongly YoY through 2018 (for example, +170.82% in March 2018 and +50.62% in August 2018).
- Low repeat rate: Only about 3.04% of customers placed more than one order (96.96% were one-time buyers), and monthly cohort retention after month 1 typically stayed under 1%.
