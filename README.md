# Data Engineering Learning Progress Map

A structured repository tracking my hands-on Data Engineering learning journey—covering SQL & relational analytics, Python ingestion pipelines, file formats, CLI tooling, and PySpark ETL.

---

## Progress Overview

| Phase | Focus Area | Status | Key Projects & Folders |
| :--- | :--- | :--- | :--- |
| **Phase 1** | SQL, Data Modeling & PostgreSQL Analytics | Completed | [Learning SQL](Phase%201/Learning%20SQL), [E-Com Analytics](Phase%201/SQL%20Analytics%20-%20Ecom/README.md), [Olist Analytics](Phase%201/SQL%20Analytics%20-%20Olist%20data/README.md) |
| **Phase 2** | Python for Data Engineering (Pandas, APIs, Bronze Ingestion, CLI) | Completed | [Python Guide](Phase%202/Python_for_Data_Engineering_Theoretical_Guide.docx), [SQL with Pandas](Phase%202/sql%20with%20pandas/README.md), [REST API](Phase%202/REST%20API/README.md), [Data Ingestion](Phase%202/Data%20ingestion/README.md), [argparse CLI](Phase%202/argparse/README.md) |
| **Phase 3** | *Upcoming* | Planned | — |
| **Phase 4** | Apache Spark Architecture & Internals | Theory Completed | [Apache Spark Theoretical Guide](Phase%204/Apache_Spark_Theoretical_Guide.docx) |
| **Phase 5** | PySpark & End-to-End ETL | Completed | [Complete ETL Guide](Phase%205/Complete_ETL_Theoretical_Guide.docx), [UrbanPulse PySpark ETL](Phase%205/Pyspark%20ETL/README.md) |

---

## Phase Breakdown

### Phase 1 — SQL & PostgreSQL Analytics
- **Setup & Core Theory:**
  - [Postgres installation.md](Phase%201/Postgres%20installation.md) — Local PostgreSQL installation and setup notes.
  - [Learning SQL](Phase%201/Learning%20SQL) — Structured notes covering SQL basics & joins (`01`), subqueries/CTEs/window functions/set ops (`02`), data modeling & warehousing (`03`), and performance/DDL/DML/transactions (`04`).
- **Projects:**
  - [SQL Analytics - Ecom](Phase%201/SQL%20Analytics%20-%20Ecom/README.md) — Table design, KPI aggregations, `DATE_TRUNC` monthly trends, and customer/discount segmentation in PostgreSQL (`SQL/analytics_SQL.sql` + exported `Results/`).
  - [SQL Analytics - Olist data](Phase%201/SQL%20Analytics%20-%20Olist%20data/README.md) — 9-table Brazilian E-Commerce analysis progressing through `LEFT JOIN` + `COALESCE`, `CASE` bucketing, window functions (`LAG` for MoM/YoY growth, `RANK`, `DENSE_RANK`, `ROW_NUMBER`, `SUM() OVER ()`), and CTE-based monthly cohort retention (`AGE`, `FIRST_VALUE`).

---

### Phase 2 — Python for Data Engineering
- **Python Theory:** [Python_for_Data_Engineering_Theoretical_Guide.docx](Phase%202/Python_for_Data_Engineering_Theoretical_Guide.docx) — Core Python fundamentals, data structures & Big-O intuition, OOP for pipelines, CSV/JSON/Parquet handling, `pandas`, `numpy`, `requests`, `logging`, `venv`/`pip`, and `psycopg2` vs. `SQLAlchemy`.
- **SQL with Pandas** ([README](Phase%202/sql%20with%20pandas/README.md) · [Notebook](Phase%202/sql%20with%20pandas/analytics_python.ipynb)):
  - Rebuilt Phase 1 PostgreSQL queries in pure `pandas`, compared outputs side-by-side against exported SQL results, and investigated edge cases such as `NULL`/`NaN` sorting differences.
- **REST API Ingestion & Storage Formats** ([README](Phase%202/REST%20API/README.md)):
  - Built [fetch_news.py](Phase%202/REST%20API/fetch_news.py) and [convert_formats.py](Phase%202/REST%20API/convert_formats.py) to pull data from the World News API with `.env` secret management, clean nested JSON and UTC timestamps, enforce nullable schemas, and compare CSV vs. Parquet storage.
- **Bronze Layer Ingestion Pipeline** ([README](Phase%202/Data%20ingestion/README.md) · [Learning Notes](Phase%202/Data%20ingestion/Learning.md) · [GitHub Repo](https://github.com/Rutwika1409/Data-Ingestion)):
  - Built [ingest.py](Phase%202/Data%20ingestion/ingest.py) to extract raw news payloads, archive timestamped JSON snapshots locally, and load append-only `JSONB` records into Supabase (`public.bronze_news_raw`), backed by offline mock unit tests ([tests/test_ingest.py](Phase%202/Data%20ingestion/tests/test_ingest.py)).
- **CLI Tooling with `argparse`** ([README](Phase%202/argparse/README.md)):
  - Built [csv_filter_cli.py](Phase%202/argparse/csv_filter_cli.py) and [argparse_practice.ipynb](Phase%202/argparse/argparse_practice.ipynb) to filter CSV datasets and export to CSV or Parquet using `pathlib.Path`, custom type validation, `nargs`, and mutually exclusive verbosity flags.

---

### Phase 4 — Apache Spark Architecture & Internals
- **Spark Theory & Architecture Diagrams:** [Apache_Spark_Theoretical_Guide.docx](Phase%204/Apache_Spark_Theoretical_Guide.docx)
  - **Cluster Architecture:** Roles of the Driver (`SparkSession`), Cluster Manager (YARN/Kubernetes/Standalone), Executors (Unified Execution & Storage Memory), DAG Scheduler, and Task Scheduler.
  - **Abstractions:** RDDs vs. DataFrames vs. Datasets and why DataFrames are preferred today.
  - **Execution Model:** Transformations (narrow vs. wide) vs. Actions, lazy evaluation, and how Applications split into Jobs, Stages, and Tasks.
  - **Partitions & Shuffles:** Why shuffles are expensive (disk spill, network I/O, serialization, skew) and how to reduce them (`broadcast()`, `coalesce()` vs. `repartition()`).
  - **Optimization & Caching:** Catalyst Optimizer (logical/physical planning, predicate pushdown, column pruning), Tungsten Engine (off-heap `UnsafeRow` memory, Whole-Stage CodeGen), and `cache()` / `persist()` storage levels.

---

### Phase 5 — PySpark & End-to-End ETL
- **ETL Theory:** [Complete_ETL_Theoretical_Guide.docx](Phase%205/Complete_ETL_Theoretical_Guide.docx)
- **UrbanPulse PySpark ETL** ([README](Phase%205/Pyspark%20ETL/README.md) · [GitHub Repo](https://github.com/Rutwika1409/City-bikes)):
  - Modular PySpark pipeline ([main.py](Phase%205/Pyspark%20ETL/main.py) & `etl/`) that extracts Citi Bike GBFS feeds, transforms station status and metadata in PySpark, writes staged Parquet datasets, loads results into Supabase PostgreSQL, and serves metrics/maps in a Streamlit dashboard ([dashboard.py](Phase%205/Pyspark%20ETL/dashboard.py)).

---

## Repository Structure

```text
Data Engineering/
├── README.md
├── .gitignore
├── Phase 1/
│   ├── Postgres installation.md
│   ├── Learning SQL/
│   ├── SQL Analytics - Ecom/
│   └── SQL Analytics - Olist data/
├── Phase 2/
│   ├── Python_for_Data_Engineering_Theoretical_Guide.docx
│   ├── argparse/
│   ├── Data ingestion/
│   ├── REST API/
│   └── sql with pandas/
├── Phase 4/
│   └── Spark_theory.docx
└── Phase 5/
    ├── ETL_theory.docx
    └── Pyspark ETL/
```

---

## Notes on Tracked Files
- Secrets (`.env`) are ignored across the repository; use `.env.example` where provided to configure API keys and Supabase credentials.
- Large raw public datasets (such as the Olist raw CSVs under `Phase 1/**/Database/`) and local raw/staged pipeline outputs are excluded via `.gitignore`, while SQL queries, schemas, Python code, notebooks, and exported `Results/` are tracked.
