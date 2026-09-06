# SQL Transformation Notebooks - Reference Guide

This folder contains SQL notebook versions of all Python transformations in the SkyHeight Airlines pipeline.

## Purpose

These notebooks serve as:
* **Reference** - SQL equivalents of Python transformations
* **Learning** - Understanding pipeline logic in SQL syntax
* **Documentation** - Alternative view of data transformations

⚠️ **Note**: These are REFERENCE notebooks, not pipeline source code. The actual pipeline uses the Python files in the `transformations/` folder.

---

## Structure

```
transformations_sql/
├── bronze/          # 4 notebooks - Auto Loader ingestion
│   ├── bronze_flights
│   ├── bronze_bookings
│   ├── bronze_aircraft
│   └── bronze_airports
│
├── silver/          # 4 notebooks - Data quality & cleaning
│   ├── silver_flights
│   ├── silver_bookings
│   ├── silver_aircraft
│   └── silver_airports
│
└── gold/            # 4 notebooks - Business metrics
    ├── gold_flight_performance_daily
    ├── gold_revenue_summary
    ├── gold_route_metrics
    └── gold_aircraft_utilization
```

---

## Transformation Patterns

### Bronze Layer (Auto Loader → Streaming Table)

**Python:**
```python
@dp.table(name="skyheight_bronze.bronze_flights")
def bronze_flights():
    return spark.readStream.format("cloudFiles") \
        .option("cloudFiles.format", "csv") \
        .option("header", "true") \
        .load("/Volumes/workspace/skyheight_bronze/source_data/")
```

**SQL Equivalent:**
```sql
CREATE OR REFRESH STREAMING TABLE skyheight_bronze.bronze_flights
COMMENT 'Raw flight operations data ingested from CSV using Auto Loader'
AS
SELECT * FROM STREAM read_files(
  '/Volumes/workspace/skyheight_bronze/source_data/',
  format => 'csv',
  header => true,
  pathGlobFilter => 'flights.csv'
)
```

---

### Silver Layer (Streaming Table with Quality Checks)

**Python:**
```python
@dp.table(name="skyheight_silver.silver_flights")
@dp.expect_or_drop("valid_flight_id", "flight_id IS NOT NULL")
def silver_flights():
    return spark.readStream.table("skyheight_bronze.bronze_flights") \
        .withColumn("flight_date", F.to_date(F.col("flight_date"))) \
        .withColumn("origin_airport", F.upper(F.trim(F.col("origin_airport"))))
```

**SQL Equivalent:**
```sql
CREATE OR REFRESH STREAMING TABLE skyheight_silver.silver_flights (
  CONSTRAINT valid_flight_id EXPECT (flight_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valid_airports EXPECT (origin_airport IS NOT NULL AND destination_airport IS NOT NULL) ON VIOLATION DROP ROW
)
COMMENT 'Clean flight operations data with proper timestamp types and calculated delay indicators'
AS
SELECT 
  TRIM(flight_id) AS flight_id,
  TRIM(flight_number) AS flight_number,
  TO_DATE(flight_date) AS flight_date,
  UPPER(TRIM(origin_airport)) AS origin_airport,
  UPPER(TRIM(destination_airport)) AS destination_airport,
  UPPER(TRIM(aircraft_registration)) AS aircraft_registration,
  TO_TIMESTAMP(scheduled_departure) AS scheduled_departure,
  TO_TIMESTAMP(actual_departure) AS actual_departure,
  TO_TIMESTAMP(scheduled_arrival) AS scheduled_arrival,
  TO_TIMESTAMP(actual_arrival) AS actual_arrival,
  CAST(delay_minutes AS INT) AS delay_minutes,
  TRIM(delay_cause) AS delay_cause,
  TRIM(status) AS status,
  CASE WHEN delay_minutes > 15 THEN TRUE ELSE FALSE END AS is_delayed,
  CASE WHEN delay_minutes <= 15 THEN TRUE ELSE FALSE END AS is_on_time
FROM STREAM(skyheight_bronze.bronze_flights)
```

---

### Gold Layer (Materialized View with Aggregations)

**Python:**
```python
@dp.materialized_view(name="skyheight_gold.gold_flight_performance_daily")
def gold_flight_performance_daily():
    return spark.read.table("skyheight_silver.silver_flights") \
        .groupBy("flight_date") \
        .agg(F.count("*").alias("total_flights"))
```

**SQL Equivalent:**
```sql
CREATE OR REFRESH MATERIALIZED VIEW skyheight_gold.gold_flight_performance_daily
COMMENT 'Daily on-time performance, delays by cause, and cancellation rates'
AS
SELECT 
  flight_date,
  COUNT(*) AS total_flights,
  SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) AS completed_flights,
  SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_flights,
  SUM(CASE WHEN is_on_time THEN 1 ELSE 0 END) AS on_time_flights,
  SUM(CASE WHEN is_delayed THEN 1 ELSE 0 END) AS delayed_flights,
  AVG(delay_minutes) AS avg_delay_minutes,
  MAX(delay_minutes) AS max_delay_minutes,
  -- Delays by cause
  SUM(CASE WHEN delay_cause = 'Weather' THEN 1 ELSE 0 END) AS weather_delays,
  SUM(CASE WHEN delay_cause = 'Technical' THEN 1 ELSE 0 END) AS technical_delays,
  SUM(CASE WHEN delay_cause = 'Air Traffic' THEN 1 ELSE 0 END) AS air_traffic_delays,
  SUM(CASE WHEN delay_cause = 'Crew' THEN 1 ELSE 0 END) AS crew_delays,
  -- Calculated metrics
  (SUM(CASE WHEN is_on_time THEN 1 ELSE 0 END) / COUNT(*) * 100) AS on_time_percentage,
  (SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*) * 100) AS cancellation_rate
FROM skyheight_silver.silver_flights
GROUP BY flight_date
ORDER BY flight_date
```

---

## Key Differences: Python vs SQL

| Aspect | Python | SQL |
|--------|--------|-----|
| **Decorator** | `@dp.table()` | `CREATE OR REFRESH STREAMING TABLE` |
| **Materialized View** | `@dp.materialized_view()` | `CREATE OR REFRESH MATERIALIZED VIEW` |
| **Streaming Read** | `spark.readStream.table()` | `STREAM(table_name)` or `FROM STREAM table_name` |
| **Batch Read** | `spark.read.table()` | `FROM table_name` (no STREAM) |
| **Expectations** | `@dp.expect_or_drop()` | `CONSTRAINT ... EXPECT ... ON VIOLATION DROP ROW` |
| **Auto Loader** | `spark.readStream.format("cloudFiles")` | `STREAM read_files()` |
| **Column Transform** | `.withColumn("col", F.func())` | `SELECT func(col) AS col` |

---

## Usage

### To View SQL Transformations:
1. Open any notebook in this folder
2. Review the SQL code equivalent
3. Compare with Python version in `transformations/` folder

### To Test SQL Code:
1. Open a SQL notebook
2. Run cells to see query plans
3. Results will match the Python pipeline output

### To Create New Transformations:
1. Start with Python version (pipeline source)
2. Use these SQL notebooks as reference
3. Both syntaxes produce identical results

---

## Complete SQL Transformation List

Each notebook contains the full SQL transformation code with:
* Table/view creation statement
* Data quality constraints
* Column transformations
* Aggregation logic
* Comments and documentation

### Bronze Layer (4 notebooks)
1. **bronze_flights** - Flight operations ingestion
2. **bronze_bookings** - Booking transactions ingestion
3. **bronze_aircraft** - Aircraft fleet ingestion
4. **bronze_airports** - Airport reference ingestion

### Silver Layer (4 notebooks)
5. **silver_flights** - Clean flight data with validation
6. **silver_bookings** - Clean bookings with fare validation
7. **silver_aircraft** - Clean fleet data
8. **silver_airports** - Clean airport data with coordinates

### Gold Layer (4 notebooks)
9. **gold_flight_performance_daily** - Daily operational KPIs
10. **gold_revenue_summary** - Revenue by class and route
11. **gold_route_metrics** - Route performance metrics
12. **gold_aircraft_utilization** - Fleet utilization analysis

---

**Created**: July 16, 2026  
**Status**: ✅ Complete - All 12 notebooks populated with SQL code  
**Purpose**: Reference and documentation (not pipeline source)
