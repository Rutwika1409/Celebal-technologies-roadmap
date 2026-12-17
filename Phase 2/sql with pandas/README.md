# SQL with Pandas - Notes and Phase 1 Comparison

## 1. What is Pandas?

Pandas is an open-source Python library used to load, clean, transform, and analyze tabular data (rows and columns, similar to spreadsheets or SQL tables).

Core data structures in pandas:
- Series: A single 1-dimensional column of data with an index.
- DataFrame: A 2-dimensional table made up of labeled rows and columns (each column is a Series).

Under the hood, pandas is built on top of NumPy, which makes column-level calculations much faster than standard Python loops.

## 2. What is SQL with Pandas?

SQL with pandas generally refers to two connected workflows in Python data engineering:

1. Connecting SQL databases to pandas:
   - Using pd.read_sql() to run a SQL query against a database (like PostgreSQL or SQLite) and receive the result directly as a DataFrame.
   - Using df.to_sql() to write a DataFrame back into a database table.

2. Rebuilding SQL operations in pure pandas:
   - Writing the same analytical logic (filtering, grouping, aggregating, joining, sorting, window calculations) directly in Python without needing a database server.
   - For example, SQL WHERE becomes boolean filtering, GROUP BY becomes .groupby().agg(), ORDER BY becomes .sort_values(), and JOIN becomes pd.merge().

## 3. How Pandas Works

A typical pandas workflow follows a simple pipeline:

1. Load data: Read from CSV, Parquet, JSON, Excel, or a SQL database (pd.read_csv(), pd.read_parquet(), pd.read_sql()).
2. Inspect data: Check shape, column types, missing values, and sample rows (df.shape, df.info(), df.head(), df.isna().sum()).
3. Clean and transform: Lowercase column names, fix data types, handle missing values, drop duplicates, and create derived columns.
4. Aggregate or join: Group rows with .groupby().agg(), combine tables with pd.merge() or pd.concat(), and sort results.
5. Export or compare: Write cleaned outputs to CSV, Parquet, or a database, or compare results against SQL exports.

## 4. When to Use Pandas (vs SQL)

When pandas is a great fit:
- The dataset fits comfortably in memory (RAM), typically from small files up to a few gigabytes.
- Doing exploratory data analysis, quick experiments, or Jupyter notebook workflows.
- Cleaning messy data (nested JSON, inconsistent text formatting, custom Python parsing) where SQL becomes awkward.
- Converting between file formats like CSV, JSON, and Parquet.
- Building lightweight Python ETL scripts and automated data checks.

When SQL / databases or distributed engines are better:
- Data is too large for one machine's RAM (use PostgreSQL/data warehouses for SQL at scale, or PySpark/DuckDB/Polars for big data).
- Multiple users or applications need concurrent reads/writes, transactions, and persistent storage.

## 5. Applications That Use Pandas

- Data engineering ETL pipelines: Extracting API or CSV data, cleaning schemas, and saving Parquet/CSV files or loading warehouse tables.
- Business and e-commerce analytics: Tracking revenue, monthly trends, customer segments, category margins, and discount performance.
- Financial and time-series analysis: Resampling stock prices, calculating rolling averages, and analyzing date ranges.
- Machine learning preprocessing: Cleaning features, encoding categories, and preparing training datasets before passing them to scikit-learn or PyTorch.
- Automated reporting and dashboards: Summarizing raw logs or operational exports for Streamlit, Plotly, or Excel reports.
- Data quality and migration testing: Comparing outputs from SQL databases against Python transformations to catch edge cases.

## 6. Benefits of Pandas

- Works with many formats out of the box: Reads and writes CSV, Parquet, JSON, Excel, and SQL databases with simple one-line functions.
- Fast vectorized operations: Applies math and string operations across entire columns at once instead of slow row-by-row Python loops.
- Flexible missing-data handling: Built-in tools (isna, fillna, dropna, min_count) make it easy to detect and control NULL/NaN behavior.
- Expressive method chaining: Clean, readable step-by-step transformations in a single pipeline.
- Strong Python ecosystem integration: Connects smoothly with pyarrow, SQLAlchemy, matplotlib, seaborn, and scikit-learn.
- Reproducible workflows: Everything lives in version-controlled scripts or notebooks that anyone can re-run top to bottom.

## 7. Phase 2 Objective and Setup

In Phase 1, used PostgreSQL and pgAdmin 4 to run SQL queries on E-commerce Dataset.csv and saved the outputs in the Phase 1 Results folder.

In Phase 2 (analytics_python.ipynb), rebuilt 5 of those queries using only pandas:

```python
from pathlib import Path
import pandas as pd

PHASE1_DIR = Path("../../Phase 1/SQL Analytics - Ecom")
DATA_PATH = PHASE1_DIR / "Database" / "E-commerce Dataset.csv"
RESULTS_DIR = PHASE1_DIR / "Results"

df = pd.read_csv(DATA_PATH)
df.columns = df.columns.str.lower()
```

How the comparison works:
1. Load E-commerce Dataset.csv directly into a pandas DataFrame (51,290 rows and 16 columns) without any database engine.
2. Run each of the 5 rebuilt queries using pandas operations.
3. Load the exported Phase 1 PostgreSQL CSV results with pd.read_csv() and compare shapes, column names, and values using compare_results().

## 8. How the 5 Phase 1 SQL Queries Map to Pandas

1. Overall Sales Performance (Phase 1 Query 1 - overall_sales):
   - SQL used COUNT(*), COUNT(DISTINCT customer_id), SUM(), AVG(), MIN(), and MAX().
   - Pandas uses len(df), df["customer_id"].nunique(), .sum(), .mean(), .min(), and .max().

2. Monthly Sales and Profit (Phase 1 Query 2 - monthly_sales):
   - SQL used DATE_TRUNC('month', order_date)::DATE, GROUP BY, and ORDER BY.
   - Pandas parses order_date with pd.to_datetime(), formats the month start using .dt.strftime("%Y-%m-01"), groups with .groupby().agg(), and sorts with .sort_values().

3. Top 10 Customers by Spending (Phase 1 Query 3 - top_10_customers):
   - SQL used GROUP BY customer_id, ORDER BY total_spending DESC, and LIMIT 10.
   - Pandas groups by customer_id, aggregates with .agg(), sorts descending with .sort_values(), and takes .head(10).

4. Sales and Profit by Category (Phase 1 Query 4 - category_performance):
   - SQL used GROUP BY product_category and ROUND(SUM(profit) * 100.0 / NULLIF(SUM(sales), 0), 2).
   - Pandas groups by product_category, guards against zero division using .where(total_revenue != 0), multiplies by 100, and rounds with .round(2).

5. Discount Impact on Sales and Profit (Phase 1 Query 7 - discount_impact):
   - SQL used CASE WHEN ... ELSE 'High Discount' END to bucket discounts, then grouped and aggregated.
   - Pandas applies a discount_tier() function with .apply() and groups by discount_category.

## 9. Comparison Results and Edge Cases

1. Exact matches on 4 queries:
   - Query 1 (overall_sales): Exact match across 1 row and 9 columns (51,290 records, 38,997 unique customers, 7,813,411.0 revenue, 3,611,186.6 profit).
   - Query 2 (monthly_sales): Exact match across all 12 months (2018-01-01 to 2018-12-01).
   - Query 4 (category_performance): Exact match across all 4 product categories (Fashion, Home & Furniture, Auto & Accessories, Electronic).
   - Query 5 (discount_impact): Exact match across all 3 active discount categories (Low Discount, Medium Discount, High Discount).

2. How NULL values sort in ORDER BY DESC (Query 3 - top_10_customers):
   - One record (customer_id = 16381) has a missing (NULL / NaN) value in sales.
   - PostgreSQL sorts NULLS FIRST by default on DESC, so 16381 appeared at row 1 in Phase 1, followed by 87989 (994.0) through 95831 (894.0).
   - Pandas defaults to na_position="last", so the true top spender (87989, 994.0) ranks first and 37805 (890.0) appears at row 10.
   - Also, pandas .sum() defaults to min_count=0, which turns an all-NaN group into 0.0 instead of NaN. Using lambda s: s.sum(min_count=1) and na_position="first" reproduces the exact Phase 1 PostgreSQL output.

3. How NULL behaves inside CASE WHEN (Query 5 - discount_impact):
   - One record (Tyre, sales = 250.0) has a missing discount value.
   - In SQL CASE WHEN, comparisons against NULL evaluate to unknown, so the row falls into ELSE 'High Discount'.
   - Using discount_tier() with .apply() behaves the same way (keeping all 51,290 records), whereas pd.cut() would turn NaN into NaN and drop that row during groupby().

## 10. Key Takeaways

- Pandas gives Python full table-manipulation power, making it easy to either query SQL databases directly or replace SQL queries with pure Python pipelines.
- Rebuilding SQL queries in pure pandas removes database and SQLite setup while matching SQL analytical results.
- Comparing pandas outputs directly against Phase 1 SQL exports highlights subtle engine differences around NULL aggregation (min_count=1), NULL sorting (NULLS FIRST vs na_position="last"), and CASE WHEN vs pd.cut() bucketing.
