Running SQL in Python & Comparing with Pandas – Notes
===================================================================

1. Why Use Python to Run SQL?
-----------------------------

In Phase 1, I used **PostgreSQL** and **pgAdmin 4** to store the dataset and run SQL queries. In Phase 2 ([analytics_python.ipynb](analytics_python.ipynb)), I moved into **Python** to run the same SQL queries and rebuild them using `pandas`.

Using Python for SQL helps because:

* **Everything stays in one place:** I can load data, run SQL queries, transform results with `pandas`, and inspect outputs in a single Jupyter notebook instead of switching between pgAdmin and Python scripts.
* **Direct DataFrame output:** `pd.read_sql()` returns SQL query results directly as a `pandas` DataFrame, ready for further cleaning, comparison, or visualization.
* **Reproducibility:** Anyone opening the notebook can run every step top-to-bottom and get the exact same outputs.

**What I understood:** SQL and `pandas` are not rivals — Python acts as the glue that lets me run SQL where SQL is cleanest, and use `pandas` where Python workflows or comparisons are needed.

---

2. Why `sqlite3` Instead of Connecting to PostgreSQL Here?
----------------------------------------------------------

Python includes `sqlite3` in its **standard library** (it comes pre-installed with Python — no `pip install` needed).

Reasons I used `sqlite3` in this notebook:

* **Zero setup / zero credentials:** It does not require starting a database server, installing extra drivers (`psycopg2`), or putting a database password inside the notebook.
* **Portable:** Anyone who opens [analytics_python.ipynb](analytics_python.ipynb) can run it immediately using just [E-commerce Dataset.csv](../Database/E-commerce%20Dataset.csv).
* **Fast in-memory execution:** `sqlite3.connect(":memory:")` creates a temporary SQL database in RAM, runs the queries cleanly, and disappears when `conn.close()` runs.
* **No manual `CREATE TABLE` needed:** Calling `df.to_sql("ecommerce_raw", conn, index=False)` automatically creates the table schema from the `pandas` DataFrame and inserts all 51,290 rows in one line.

### When would I use `sqlite3` vs PostgreSQL in Python?

| Feature | `sqlite3` (`:memory:` / `.db` file) | PostgreSQL (`psycopg2` + `sqlalchemy`) |
| :--- | :--- | :--- |
| **Setup** | Built into Python, no server needed | Requires running server, driver, and credentials |
| **Best for** | Notebooks, quick SQL on CSVs, learning, testing | Persistent storage, large multi-user/production data |
| **Table creation** | `df.to_sql()` creates the table automatically | Table already exists from Phase 1 (just fetch/query it) |

**What I understood:** `sqlite3` is a lightweight SQL engine built right into Python. For learning, prototyping, and running SQL on a CSV file inside a notebook, it removes all server/password friction while still letting me write real SQL.

---

3. How I Executed SQL Using Python (Step-by-Step)
-------------------------------------------------

Inside [analytics_python.ipynb](analytics_python.ipynb), the workflow takes only a few lines:

### Step 1: Load the CSV into `pandas`
```python
import sqlite3
import pandas as pd

df = pd.read_csv("../Database/E-commerce Dataset.csv")
df.columns = df.columns.str.lower()
```
Lowercasing the column names (`df.columns.str.lower()`) makes them match the snake_case column names used in Phase 1 (`order_date`, `customer_id`, `product_category`, `sales`, `quantity`, `discount`, `profit`).

### Step 2: Create an in-memory SQLite table
```python
conn = sqlite3.connect(":memory:")
df.to_sql("ecommerce_raw", conn, index=False)
```
* `sqlite3.connect(":memory:")` opens a temporary database in memory.
* `df.to_sql("ecommerce_raw", conn, index=False)` creates the `ecommerce_raw` table and loads every row from `df` without needing a `CREATE TABLE` statement or `index` column.

### Step 3: Run SQL queries with `pd.read_sql()`
```python
q1_sql = pd.read_sql("""
    SELECT
        COUNT(*) AS total_records,
        COUNT(DISTINCT customer_id) AS unique_customers,
        SUM(sales) AS total_revenue
    FROM ecommerce_raw
""", conn)
```
`pd.read_sql(query, conn)` sends the SQL string to `conn` and returns the result as a DataFrame.

### Step 4: Close the connection at the end
```python
conn.close()
```

### Bonus: How this works with PostgreSQL instead
If I want to run SQL queries directly against my existing Phase 1 PostgreSQL database (`ecommerce_analytics`), I still do **not** need `CREATE TABLE` because `ecommerce_raw` is already stored there. I would only swap the `conn` setup to:

```python
from sqlalchemy import create_engine

# Requires: pip install psycopg2-binary
engine = create_engine("postgresql+psycopg2://postgres:YOUR_PASSWORD@localhost:5432/ecommerce_analytics")

# Fetch the full table or run any SELECT query directly
df = pd.read_sql("SELECT * FROM ecommerce_raw", engine)
q1_sql = pd.read_sql("SELECT COUNT(*) AS total_records FROM ecommerce_raw", engine)
```

---

4. SQL to Pandas Translation Reference (5 Phase 1 Queries)
----------------------------------------------------------

Here is how the 5 SQL queries in [analytics_SQL.sql](../SQL/analytics_SQL.sql) map to `pandas`:

| SQL Concept | SQL Example | Pandas Equivalent |
| :--- | :--- | :--- |
| Total rows | `COUNT(*)` | `len(df)` or `.agg(..., "size")` |
| Unique count | `COUNT(DISTINCT customer_id)` | `df["customer_id"].nunique()` |
| Aggregations | `SUM(sales)`, `AVG(discount)` | `df["sales"].sum()`, `df["discount"].mean()` |
| Grouping | `GROUP BY product_category` | `df.groupby("product_category", as_index=False).agg(...)` |
| Sorting & Top-N | `ORDER BY total_spending DESC LIMIT 10` | `.sort_values("total_spending", ascending=False).head(10)` |
| Month truncation | `DATE_TRUNC('month', order_date)` *(PG)* / `strftime('%Y-%m-01', order_date)` *(SQLite)* | `pd.to_datetime(df["order_date"]).dt.strftime("%Y-%m-01")` |
| Conditional buckets | `CASE WHEN ... ELSE ... END` | `df["discount"].apply(discount_tier)` |
| Safe division & rounding | `ROUND(SUM(profit) * 100.0 / NULLIF(SUM(sales), 0), 2)` | `(total_profit * 100 / total_revenue).round(2)` |

---

5. Key Differences & Edge Cases Found When Comparing Results
------------------------------------------------------------

Rebuilding the SQL queries in `pandas` uncovered real behavioral differences between SQL engines and `pandas`:

1. **How `NULL` values sort in `ORDER BY ... DESC` (Query 3 – Top 10 Customers):**
   * One record (`customer_id = 16381`) has a `NULL` value in `sales`.
   * **PostgreSQL** sorts `NULLS FIRST` by default on `DESC`, so `16381` appeared as row #1 in [top_10_customers](../Results/top_10_customers).
   * **SQLite** and **`pandas`** (`na_position="last"` by default) sort `NULL`/`NaN` last, so the true highest spender (`customer_id = 87989`, `994.0`) appears at #1.
   * Also, `pandas` `groupby().sum()` turns an all-`NaN` group into `0.0` unless `min_count=1` is specified, whereas SQL returns `NULL`.

2. **How `NULL` behaves inside `CASE WHEN ... ELSE` (Query 5 / Phase 1 Query #7 – Discount Impact):**
   * One record (`Tyre`, `sales = 250.0`) has a `NULL` `discount`.
   * In SQL `CASE WHEN discount = 0 ... WHEN discount <= 0.10 ... WHEN discount <= 0.30 ... ELSE 'High Discount'`, all comparisons against `NULL` evaluate to unknown, so the row falls into `ELSE 'High Discount'`.
   * Writing a Python helper `discount_tier(d)` with `.apply()` behaves the exact same way (`total_records = 51,290` across all tiers), whereas `pd.cut()` would turn `NaN` into `NaN` and silently drop that row during `groupby()`.

3. **SQL dialect differences (`DATE_TRUNC` vs `strftime`):**
   * PostgreSQL uses `DATE_TRUNC('month', order_date)::DATE`, while SQLite uses `strftime('%Y-%m-01', order_date)`. Both return `'2018-01-01'` through `'2018-12-01'`.

---

6. My Key Takeaways
-------------------

* I can execute SQL directly inside Python without setting up a database server or writing `CREATE TABLE` by loading a CSV into `pandas` and pushing it into `sqlite3` with `df.to_sql()`.
* `pd.read_sql()` bridges SQL and `pandas` smoothly by returning SQL results straight into a DataFrame.
* Rebuilding SQL queries in `pandas` helps catch hidden data quality issues (like missing values in `sales` and `discount`) and shows how PostgreSQL, SQLite, and `pandas` handle `NULL` values differently.
