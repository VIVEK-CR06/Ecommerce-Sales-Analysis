# Ecommerce Sales & Returns Dataset v1.0.1

Practice ecommerce analysis with linked customers, products, orders, payments, and refunds. Choose prepared files for reporting or source tables for SQL, Python, and data-modeling projects.

This is synthetic educational data generated to model a fictional business. It does not represent a real company or establish industry benchmarks.

## Contents

- `customers`: 20,000 rows
- `products`: 1,200 rows
- `orders`: 100,000 rows
- `order_items`: 237,537 rows
- `payments`: 105,388 rows
- `refunds`: 7,910 rows

The source CSV ZIP preserves normalized source tables. SQLite contains the same
tables. XLSX and Parquet contain an analysis-ready denormalized view. Starter
examples demonstrate safe read-only exploration.

## Reproducibility

Built by `datasets/generate.py` with version `1.0.1` and seed
`2025090501`. See `manifest.json` for row profiles, reference outputs,
validation checks, file sizes, and SHA-256 checksums.

## Changes

- 1.0.1 (2026-11-22): Decimal columns in the analysis-ready XLSX and Parquet files are stored as numbers, not text, so SUM, AVERAGE, and PivotTables work without conversion.
- The workbook header row is frozen and filterable.
- The source CSV and SQLite tables hold the same rows and values as 1.0.0.

## License

See `LICENSE.txt`. Limitations from the catalog:
- This is synthetic educational data generated to model a fictional business. It does not represent a real company or establish industry benchmarks.
- All monetary values are USD.
- No PII is included.
