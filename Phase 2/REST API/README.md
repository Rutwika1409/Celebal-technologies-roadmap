# Notes - API Ingestion, Cleaning, and Storage Formats

## 1. Data Ingestion from a REST API

Data ingestion is the process of pulling raw data from a source (like a REST API) into a pipeline before transforming or storing it.

How fetching data from an API works:
1. Configuration and secrets: API keys should live in environment variables or a .env file rather than hardcoded in scripts, and .env should be gitignored so credentials are never committed.
2. Query parameters and filtering: APIs accept filters through URL query parameters (such as language, category, search keywords, or result limits). Optional parameters left blank in config should be omitted instead of sent as empty strings, and inputs like page/result counts should be validated before making the request.
3. Authentication: Keys are usually passed in HTTP headers (such as x-api-key) rather than query strings so they do not end up in server URL logs.
4. Sending the request: Make an HTTP GET request with a timeout so the script does not hang if the server stalls.
5. Validating the response: Check the HTTP status code before parsing JSON, and verify that the expected key or list exists in the returned payload before passing data downstream.

## 2. How Data Cleaning Works

Raw API JSON is rarely ready for analysis or storage. Cleaning turns inconsistent, nested, or untyped records into a predictable tabular dataset.

Key steps when cleaning raw API data:
1. Whitespace and formatting cleanup: Text fields from web articles often contain extra spaces, tabs, and embedded newlines. Splitting and rejoining text normalizes whitespace, and blank strings can be converted to missing values (NA).
2. Flattening nested fields: APIs often return arrays (like a list of authors) alongside single-value fields. Merging and deduplicating them into a single clean column avoids redundant fields.
3. Standardizing text categories: Lowercasing fields like language, country codes, and categories prevents duplicate groupings caused by inconsistent casing.
4. Parsing timestamps consistently: Date strings from APIs should be parsed into proper UTC datetime types rather than left as plain text, and stamping an ingestion timestamp (fetched_at_utc) helps track when the data was pulled.
5. Enforcing schema and nullable types: Standard integer types fail or turn into floats when a column has missing values. Using nullable types (like pandas Int64 for integers and string for text) keeps types consistent across both populated and empty datasets.
6. Handling missing data and duplicates: Drop rows missing critical identifiers (like id or title), deduplicate using unique keys (id and url), and sort records consistently.
7. Adding derived fields: Simple calculated columns (like word count) can be added during cleaning while the data is already in memory.

## 3. Saving to Different Formats (CSV vs Parquet)

Once cleaned, tabular data can be exported to different file formats depending on how it will be used.

- CSV (Comma-Separated Values): A plain-text, row-by-row format. It is easy to open in Excel or text editors and works everywhere, using UTF-8 encoding (utf-8-sig helps Excel read special characters properly). However, CSV does not store column data types—dates turn back into strings and integers with nulls can lose their types when read back.
- Parquet: A binary, columnar storage format (written via engines like pyarrow). It stores each column's values together along with schema metadata and compression (such as snappy, gzip, or zstd).

## 4. Why Parquet Helps

1. Schema preservation: Parquet remembers exact column types (integers, floats, strings, UTC timestamps), so reading it back restores the exact schema without re-parsing dates or guessing types.
2. Columnar storage and faster reads: Because values from the same column sit together, analytical tools can read only the columns they need instead of scanning entire rows, and compression works much better on similar values stored side by side.
3. Smaller storage at scale: On larger datasets (thousands or millions of rows), Parquet files are much smaller and faster to read than CSV.
4. Small-file caveat: On very small datasets (like 10 rows of long text), Parquet can actually be slightly larger than CSV because of its fixed schema and footer metadata overhead, even if read speed is already slightly faster.

## 5. Pipeline Design Notes

- Keep stages modular without unnecessary files: Separating extract, clean, and save into distinct functions keeps responsibilities clear without forcing intermediate JSON files or duplicated boilerplate across multiple scripts.
- Logging vs simple output: Parquet files do not require Python logging. Logging is useful for scheduled or production pipelines that need timestamps and error tracking, while simple print output is fine for small local scripts.
