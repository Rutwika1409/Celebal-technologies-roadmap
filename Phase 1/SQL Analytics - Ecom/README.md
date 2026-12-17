E-Commerce Sales Analytics – SQL Learning Outcomes
==================================================

Project overview
----------------

**Objective:** Analyse an e-commerce dataset using PostgreSQL to understand sales performance, customer behaviour, product performance, payment preferences and profitability.

**Database:** PostgreSQL**Table:** ecommerce\_raw**Approach:** SQL-based data analysis using aggregate functions, grouping, conditional statements, CTEs and window functions.

Table creation – ecommerce\_raw
-------------------------------

**Purpose:** Create a table to store the raw e-commerce dataset.

**Concepts used:**

*   CREATE TABLE – Creates a new table in the database.
*   Data types – Define what kind of values each column can store.
*   VARCHAR – Stores variable-length text.
*   DATE and TIME – Store date and time values separately.
*   NUMERIC – Stores precise numerical values, particularly useful for sales and profit.
*   BIGINT – Stores large integer values such as customer IDs.
    

**Learning outcome:**

Understand how to create a relational database table, select appropriate data types and structure raw data before performing analysis.

**Expected result:**

An empty table named ecommerce\_raw with 16 columns, ready for importing the dataset.

1\. Overall Sales Performance
-----------------------------

**Objective:** Get an overall summary of the dataset and understand the business's sales performance.

**Concepts used:**

*   COUNT(\*) – Counts the total number of records.    
*   COUNT(DISTINCT) – Counts unique customer IDs.
*   SUM() – Calculates total revenue, profit and quantity.
*   AVG() – Calculates average sales and discount values.
*   MIN() and MAX() – Identify the earliest and latest dates.
*   Column aliases using AS – Give meaningful names to output columns.
    

**Theoretical explanation:**

Aggregate functions perform calculations on multiple rows and return a summary value. Instead of examining every individual record, they help us understand the overall dataset through key performance indicators (KPIs).

DISTINCT removes repeated values while counting, allowing us to identify the number of unique customers rather than counting every customer appearance.

**Expected result:**

A single summary row containing:

*   Total records and unique customers.
*   Total revenue, profit and quantity sold.
*   Average sales and discount.
*   First and last recorded dates.
    

**Learning outcome:**

Learn how to use aggregate functions to calculate business KPIs and generate an overall summary from raw data.

2\. Monthly Sales and Profit
----------------------------

**Objective:** Analyse how sales, revenue and profit change from month to month.

**Concepts used:**

*   DATE\_TRUNC() – Groups dates into monthly periods.
*   GROUP BY – Combines records belonging to the same month.
*   SUM() and COUNT() – Calculate monthly totals.
*   ORDER BY – Sorts the results chronologically.
*   Type casting using ::DATE – Converts the truncated timestamp into a date.
    

**Theoretical explanation:**

Business data is often analysed over specific time periods to identify trends and seasonal patterns.

DATE\_TRUNC() is a PostgreSQL date function that removes smaller time units from a date or timestamp. When used with 'month', all dates belonging to the same month are grouped under the first day of that month.

GROUP BY then aggregates the records for each month.

**Expected result:**

A monthly summary showing:

*   Month and year.
*   Number of records.
*   Monthly revenue and profit.
*   Total quantity sold.
    

The output should contain approximately 12 monthly records for the 2018 dataset, assuming all months are represented.

**Learning outcome:**

Understand date-based analysis, grouping and aggregation to identify monthly business trends.

3\. Top 10 Customers
--------------------

**Objective:** Identify the customers who contribute the highest amount of sales revenue.

**Concepts used:**

*   GROUP BY – Groups records by customer ID.
*   COUNT(\*) – Counts records associated with each customer.
*   SUM() – Calculates each customer's total spending, profit and quantity.
*   ORDER BY DESC – Sorts customers from highest to lowest spending.
*   LIMIT 10 – Returns only the first 10 rows.
    

**Theoretical explanation:**

Customer-level aggregation helps businesses identify their most valuable customers.

Instead of analysing individual transactions or records, we group the dataset by customer ID and calculate the total contribution of each customer.

ORDER BY DESC arranges the highest values first, while LIMIT restricts the output to a specified number of records.

**Expected result:**

A list of 10 customers with the highest recorded sales, along with their:

*   Customer ID.
*   Number of records.
*   Total spending.
*   Total profit contribution.
*   Total quantity.
    

**Learning outcome:**

Learn how to group data by customers, calculate customer-level metrics and retrieve top-performing records.

4\. Category Performance
------------------------

**Objective:** Compare product categories based on sales, quantity, revenue and profitability.

**Concepts used:**

*   GROUP BY – Groups records by product category.
*   COUNT() and SUM() – Calculate category-level metrics.
*   ROUND() – Rounds numerical results to two decimal places.
*   NULLIF() – Prevents division-by-zero errors.
*   Calculated columns – Create a profit margin percentage.
*   ORDER BY – Sorts categories by revenue.
    

**Theoretical explanation:**

Businesses need to understand which product categories generate the highest revenue and which are more profitable.

Profit margin measures how much profit is generated for every unit of revenue.

Formula:

Profit Margin = (Total Profit / Total Revenue) × 100

NULLIF(value, 0) returns NULL when the value is zero. This prevents a division-by-zero error when calculating the percentage.

ROUND() makes the calculated percentage easier to read.

**Expected result:**

A category-wise report containing:

*   Product category.
*   Total records and quantity sold.
*   Total revenue and profit.
*   Profit margin percentage.
    

Categories will be arranged from highest to lowest revenue.

**Learning outcome:**

Understand how to combine aggregate functions with mathematical calculations to generate business performance metrics.

5\. Top 10 Products
-------------------

**Objective:** Identify the products that generate the highest revenue.

**Concepts used:**

*   GROUP BY – Groups records by product and category.
*   SUM() – Calculates total quantity, revenue and profit.
*   AVG() – Calculates average discount.
*   ORDER BY DESC – Sorts products by revenue.
*   LIMIT 10 – Displays the top 10 products.
    

**Theoretical explanation:**

Product-level analysis helps businesses identify their best-selling and highest-revenue-generating products.

Grouping by both product name and category ensures that products are analysed within their respective categories.

Aggregate functions calculate the overall contribution of each product rather than treating every record separately.

**Expected result:**

A list of the 10 highest-revenue products showing:

*   Product name and category.
*   Total quantity sold.
*   Total revenue and profit.
*   Average discount.
    

**Learning outcome:**

Learn how to perform product-level aggregation and identify top-performing products using sorting and filtering.

6\. Most Common Payment Method
------------------------------

**Objective:** Understand which payment methods are most commonly associated with sales and which contribute the most revenue.

**Concepts used:**

*   GROUP BY – Groups records by payment method.
*   COUNT(\*) – Counts records for each payment method.
*   SUM() – Calculates total revenue.
*   AVG() – Calculates average record-level sales.
*   ORDER BY DESC – Sorts payment methods by revenue.
    

**Theoretical explanation:**

Payment analysis helps businesses understand customer payment preferences and the revenue associated with different payment methods.

Grouping records by payment method allows us to compare the performance of each method.

It is important to distinguish between popularity and revenue contribution. A payment method may appear in more records but may not necessarily generate the highest revenue.

**Expected result:**

A summary of each payment method showing:

*   Number of records.
*   Total revenue.
*   Average sales per record.
    

The payment methods are arranged from highest to lowest revenue.

**Learning outcome:**

Understand categorical aggregation and learn how to compare business metrics across different groups.

7\. Discount Impact Analysis
----------------------------

**Objective:** Analyse how different discount levels relate to revenue and profitability.

**Concepts used:**

*   CASE WHEN – Creates conditional categories.
*   GROUP BY – Groups records into discount categories.
*   COUNT() – Counts records in each category.
*   AVG() and SUM() – Calculate average discount, revenue and profit.
*   ROUND() – Rounds profit margin.
*   NULLIF() – Prevents division by zero.
    

**Theoretical explanation:**

Discounts are a common business strategy used to encourage purchases. However, higher discounts do not always result in higher profitability.

The CASE statement works like conditional logic in programming. It checks conditions one by one and assigns a corresponding label.

For this analysis, discounts are classified into four groups:

*   No Discount – 0%.
*   Low Discount – Up to 10%.
*   Medium Discount – Above 10% and up to 30%.
*   High Discount – Above 30%.
    

The results can be compared to understand how revenue and profit margins differ across these groups.

**Expected result:**

A summary of discount categories showing:

*   Number of records.
*   Average discount.
*   Total revenue and profit. 
*   Profit margin percentage.
    

**Learning outcome:**

Learn conditional categorisation using CASE WHEN and understand how to perform grouped analysis using calculated categories.

**Note:** These conditions assume the discount column stores decimal values between 0 and 1. Verify the actual values in the dataset before interpreting the categories.

8\. Repeat Purchase Rate
------------------------

**Objective:** Estimate how many customers made purchases on multiple occasions compared with customers who purchased only once.

**Concepts used:**

*   WITH – Defines a Common Table Expression (CTE).
*   COUNT(DISTINCT) – Counts unique date-time combinations.
*   WHERE – Excludes records with missing customer IDs, dates or times.
*   GROUP BY – Calculates purchase occasions for each customer.
*   FILTER (WHERE ...) – Applies conditions inside aggregate functions.
*   ROUND() and NULLIF() – Calculate and format the repeat purchase percentage.
    

**Theoretical explanation:**

Customer retention is an important business metric because repeat customers can contribute to long-term revenue.

A Common Table Expression (CTE) allows us to create a temporary named result that can be referenced by the main query.

In this query, the CTE first calculates the number of distinct purchase occasions for each customer.

The main query then classifies customers into two groups:

*   Repeat customers – More than one purchase occasion.
*   One-time customers – Exactly one purchase occasion.
    

The repeat purchase rate is calculated using:

Repeat Purchase Rate = (Repeat Customers / Total Customers) × 100

FILTER (WHERE ...) allows us to count only the records that satisfy a particular condition within an aggregate function.

**Expected result:**

A single summary row showing:

*   Total customers considered.
*   Number of repeat customers.
*   Number of one-time customers.
*   Repeat purchase rate percentage.
    

**Learning outcome:**

Understand CTEs, conditional aggregation and customer-level analysis. Learn how to break a complex calculation into smaller logical steps.

**Important limitation:** The dataset does not contain an order ID. Therefore, distinct date-time combinations are used as an estimate of purchase occasions. This is not a confirmed order count.

9\. Top 3 Products in Each Category
-----------------------------------

**Objective:** Identify the three highest-revenue products within every product category.

**Concepts used:**

*   Multiple CTEs – Break the analysis into separate steps.
*   GROUP BY – Calculates total revenue for each product.
*   RANK() – Assigns rankings based on revenue.
*   PARTITION BY – Restarts ranking for each category.
*   ORDER BY inside a window function – Determines the ranking order.
*   WHERE – Filters the final ranked results.
    

**Theoretical explanation:**

Sometimes businesses need to identify top-performing products within individual categories rather than across the entire dataset.

The first CTE calculates the total revenue generated by each product.
The second CTE applies the RANK() window function to rank products based on revenue.
PARTITION BY divides the data into separate groups. Here, each product category gets its own ranking.

Unlike GROUP BY, window functions do not collapse the result into fewer rows. They calculate values while retaining the individual records.

RANK() assigns the same rank to tied values and skips the next rank after a tie.

**Expected result:**

A list of the top three ranked products within each category, showing:

*   Product category.
*   Product name.
*   Total revenue.
*   Product rank.
    

If products have equal revenue, more than three products may appear in a category.

**Learning outcome:**

Understand window functions, ranking and partitioning. Learn how to solve top-N-per-group problems using SQL.

10\. Customer Segmentation
--------------------------

**Objective:** Divide customers into spending categories based on their total recorded spending.

**Concepts used:**

*   Multiple CTEs – Separate customer aggregation from segmentation.
*   GROUP BY – Calculates total spending for each customer.
*   SUM() – Calculates customer-level spending.
*   CASE WHEN – Assigns customers to spending categories.
*   COUNT() – Counts customers in each segment.
*   AVG() – Calculates average spending per segment.
*   ORDER BY – Sorts segments by revenue contribution.
    

**Theoretical explanation:**

Customer segmentation is the process of dividing customers into groups based on shared characteristics or behaviour.

In this analysis, customers are segmented using their total recorded spending.
The first CTE calculates the spending of each customer.
The second CTE uses conditional logic to assign a segment:

*   High Value – Spending of 800 or more.
*   Medium Value – Spending between 300 and 799.99.
*   Low Value – Spending below 300.
    

The final query groups customers by their assigned segment and calculates the average spending and total revenue for each group.

**Expected result:**

A summary containing:

*   Customer segment.
*   Number of customers in each segment.
*   Average customer spending.
*   Total revenue contributed by each segment.
    

**Learning outcome:**

Learn how to combine CTEs, aggregate functions and conditional statements to perform customer segmentation and business analysis.

**Note:** The spending thresholds are illustrative values chosen for this exercise, not predefined industry standards.

11\. Top 10 Customers Using DENSE\_RANK()
-----------------------------------------

**Objective:** Rank customers based on their total spending and identify the highest-spending customers.

**Concepts used:**

*   CTEs – Organise the analysis into multiple steps.
*   SUM() – Calculates total spending per customer.
*   WHERE IS NOT NULL – Excludes missing customer IDs.
*   DENSE\_RANK() – Assigns rankings based on spending.
*   ORDER BY DESC – Ranks customers from highest to lowest spending.
*   LIMIT – Restricts the displayed output.
    

**Theoretical explanation:**

Ranking functions are useful when businesses need to compare records based on a particular metric.

DENSE\_RANK() assigns a ranking to every row based on the specified order.

For example:

CustomerSpendingDense rankA10001B9002C9002D8003

Notice that customers B and C receive the same rank because their spending is equal. The next customer receives rank 3 rather than rank 4.

The query first calculates total customer spending and then applies DENSE\_RANK() to rank customers.

**Expected result:**

A ranked list of customers showing:

*   Customer ID.
*   Total spending.
*   Spending rank.
    

**Learning outcome:**

Understand ranking window functions and the difference between ranking records using DENSE\_RANK() and simply sorting them using ORDER BY.

SQL concepts covered in this project
------------------------------------

By completing these queries, the following PostgreSQL concepts are practised:

CategoryConceptsTable creationCREATE TABLE, data typesBasic queryingSELECT, WHERE, DISTINCTAggregationCOUNT, SUM, AVG, MIN, MAXGrouping and sortingGROUP BY, ORDER BY, LIMITConditional logicCASE WHEN, FILTERDate operationsDATE\_TRUNC, type castingCalculationsROUND, NULLIF, arithmetic operatorsCTEsWITH, multiple CTEsWindow functionsRANK, DENSE\_RANK, PARTITION BYData handlingNULL checks, excluding missing values

Final project learning outcome
------------------------------

After completing this project, I should be able to:

1.  Create and manage a PostgreSQL table using appropriate data types.
2.  Write SQL queries to retrieve, filter, group and aggregate data.
3.  Calculate business metrics such as revenue, profit margin and repeat purchase rate.
4.  Perform customer and product-level analysis using conditional logic and CTEs.
5.  Apply window functions to rank records and solve analytical problems.
6.  Interpret SQL query outputs and translate them into meaningful business insights.
    

The main objective is not just to write SQL queries, but to understand how SQL can be used to analyse real-world business data and support data-driven decisions.