# SQL Notebooks - Quick Start Guide

## ✅ What Was Created

**12 SQL Notebooks** organized in medallion architecture:

```
transformations_sql/
├── bronze/
│   ├── bronze_flights         ← Auto Loader CSV ingestion
│   ├── bronze_bookings        ← Auto Loader CSV ingestion
│   ├── bronze_aircraft        ← Auto Loader CSV ingestion
│   └── bronze_airports        ← Auto Loader CSV ingestion
│
├── silver/
│   ├── silver_flights         ← Data cleaning + quality checks
│   ├── silver_bookings        ← Data cleaning + quality checks
│   ├── silver_aircraft        ← Data cleaning + quality checks
│   └── silver_airports        ← Data cleaning + quality checks
│
└── gold/
    ├── gold_flight_performance_daily    ← Daily KPIs
    ├── gold_revenue_summary             ← Revenue metrics
    ├── gold_route_metrics               ← Route performance
    └── gold_aircraft_utilization        ← Fleet metrics
```

## 📚 Reference Documents

* **README.md** - Complete guide with Python vs SQL comparison
* **ALL_TRANSFORMATIONS.sql** - All 12 SQL transformations in one file
* **QUICK_START.md** - This file

---

## 🚀 How to Use

### View SQL Equivalents

1. **Open any notebook**
   * Browse to `transformations_sql/` folder
   * Open notebook (e.g., `bronze_flights`)
   * Review SQL transformation code

2. **Compare with Python**
   * Python source: `transformations/bronze/flights.py`
   * SQL reference: `transformations_sql/bronze/bronze_flights`
   * Both produce identical results

### Run SQL Queries

```sql
-- Sample any table
SELECT * FROM skyheight_bronze.bronze_flights LIMIT 10;

-- Check data quality
SELECT COUNT(*) FROM skyheight_silver.silver_flights;

-- View business metrics
SELECT * FROM skyheight_gold.gold_flight_performance_daily
ORDER BY flight_date DESC;
```

### Copy SQL for New Projects

1. Open `ALL_TRANSFORMATIONS.sql`
2. Find the transformation you need
3. Copy and adapt for your use case

---

## 📊 Key Transformations

### Bronze Layer Pattern
```sql
-- Auto Loader streaming ingestion
CREATE OR REFRESH STREAMING TABLE schema.table_name
AS SELECT * FROM STREAM read_files(
  '/Volumes/path/to/files/',
  format => 'csv',
  header => true,
  pathGlobFilter => 'filename.csv'
);
```

### Silver Layer Pattern
```sql
-- Streaming table with quality checks
CREATE OR REFRESH STREAMING TABLE schema.table_name (
  CONSTRAINT check_name EXPECT (condition) ON VIOLATION DROP ROW
)
AS SELECT 
  TRIM(col1) AS col1,
  TO_DATE(col2) AS col2,
  UPPER(TRIM(col3)) AS col3
FROM STREAM(bronze_table);
```

### Gold Layer Pattern
```sql
-- Materialized view with aggregations
CREATE OR REFRESH MATERIALIZED VIEW schema.table_name
AS SELECT 
  date_col,
  COUNT(*) AS total,
  AVG(metric) AS avg_metric
FROM silver_table
GROUP BY date_col
ORDER BY date_col;
```

---

## 🔍 What Each Notebook Contains

Each notebook includes:

1. **Title & Description** - Purpose and metadata
2. **CREATE Statement** - Full SQL transformation
3. **Verification Query** - Sample data output
4. **Comments** - Explanation of logic

---

## ⚠️ Important Notes

### These are REFERENCE notebooks
* **NOT pipeline source code**
* Pipeline runs Python files from `transformations/`
* SQL notebooks are for learning and documentation

### To add to pipeline
* Would need to be added to pipeline settings as SQL source files
* Python transformations are already configured and running
* SQL versions show equivalent logic for reference

### Data Quality
* Silver layer has `EXPECT` constraints
* `ON VIOLATION DROP ROW` = `@dp.expect_or_drop` in Python
* `ON VIOLATION FAIL UPDATE` = `@dp.expect_or_fail` in Python

---

## 🎯 Common Use Cases

### 1. Learning Pipeline Logic
* Open SQL notebook
* Read transformation step-by-step
* Compare with Python version

### 2. Debugging Data Issues
* Query tables directly with SQL
* Validate data at each layer
* Trace transformations

### 3. Creating Reports
* Use gold layer SQL queries
* Build dashboards from queries
* Export for external tools

### 4. Documentation
* Show stakeholders transformation logic
* SQL is often more accessible than Python
* Reference for audit/compliance

---

## 📈 Next Steps

1. **Explore notebooks** - Open and review each transformation
2. **Run queries** - Execute cells to see results
3. **Compare outputs** - Verify SQL matches Python pipeline
4. **Adapt for new projects** - Use as templates

---

## 🔗 Related Resources

* **Python Pipeline** - `/transformations/` folder
* **Data Files** - `/Volumes/workspace/skyheight_bronze/source_data/`
* **Pipeline Settings** - Pipeline configuration in UI
* **GitHub Repo** - `riyakh/Skyheight_airlines_databricks`

---

**Status**: ✅ All 12 SQL notebooks created and documented  
**Created**: July 16, 2026  
**Purpose**: Reference, learning, and documentation
