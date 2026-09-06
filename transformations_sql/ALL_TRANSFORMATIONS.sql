-- ============================================================================
-- SKYHEIGHT AIRLINES - COMPLETE SQL TRANSFORMATIONS REFERENCE
-- ============================================================================
-- This file contains all 12 SQL transformations equivalent to the Python pipeline
-- Use these as reference for understanding the pipeline logic in SQL syntax
-- ============================================================================

-- ============================================================================
-- BRONZE LAYER: AUTO LOADER INGESTION (4 Tables)
-- ============================================================================

-- 1. BRONZE_FLIGHTS
-- Raw flight operations data
CREATE OR REFRESH STREAMING TABLE skyheight_bronze.bronze_flights
COMMENT 'Raw flight operations data ingested from CSV using Auto Loader'
AS
SELECT * FROM STREAM read_files(
  '/Volumes/workspace/skyheight_bronze/source_data/',
  format => 'csv',
  header => true,
  pathGlobFilter => 'flights.csv'
);

-- 2. BRONZE_BOOKINGS
-- Raw booking transactions
CREATE OR REFRESH STREAMING TABLE skyheight_bronze.bronze_bookings
COMMENT 'Raw booking data ingested from CSV using Auto Loader'
AS
SELECT * FROM STREAM read_files(
  '/Volumes/workspace/skyheight_bronze/source_data/',
  format => 'csv',
  header => true,
  pathGlobFilter => 'bookings.csv'
);

-- 3. BRONZE_AIRCRAFT
-- Raw aircraft fleet data
CREATE OR REFRESH STREAMING TABLE skyheight_bronze.bronze_aircraft
COMMENT 'Raw aircraft fleet data ingested from CSV using Auto Loader'
AS
SELECT * FROM STREAM read_files(
  '/Volumes/workspace/skyheight_bronze/source_data/',
  format => 'csv',
  header => true,
  pathGlobFilter => 'aircraft.csv'
);

-- 4. BRONZE_AIRPORTS
-- Raw airport reference data
CREATE OR REFRESH STREAMING TABLE skyheight_bronze.bronze_airports
COMMENT 'Raw airport data ingested from CSV using Auto Loader'
AS
SELECT * FROM STREAM read_files(
  '/Volumes/workspace/skyheight_bronze/source_data/',
  format => 'csv',
  header => true,
  pathGlobFilter => 'airports.csv'
);

-- ============================================================================
-- SILVER LAYER: DATA QUALITY & TRANSFORMATION (4 Tables)
-- ============================================================================

-- 5. SILVER_FLIGHTS
-- Clean flight data with validation and calculated fields
CREATE OR REFRESH STREAMING TABLE skyheight_silver.silver_flights (
  CONSTRAINT valid_flight_id EXPECT (flight_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valid_airports EXPECT (origin_airport IS NOT NULL AND destination_airport IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valid_delay EXPECT (delay_minutes >= 0 OR delay_minutes IS NULL)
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
  CASE WHEN delay_minutes <= 15 THEN TRUE ELSE FALSE END AS is_on_time,
  CAST(passengers_booked AS INT) AS passengers_booked
FROM STREAM(skyheight_bronze.bronze_flights);

-- 6. SILVER_BOOKINGS
-- Clean booking data with fare validation
CREATE OR REFRESH STREAMING TABLE skyheight_silver.silver_bookings (
  CONSTRAINT valid_booking_id EXPECT (booking_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valid_flight_id EXPECT (flight_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valid_fare EXPECT (fare_amount > 0) ON VIOLATION DROP ROW
)
COMMENT 'Clean booking data with proper date types and validated fare amounts'
AS
SELECT 
  TRIM(booking_id) AS booking_id,
  TRIM(flight_id) AS flight_id,
  TRIM(flight_number) AS flight_number,
  TO_DATE(booking_date) AS booking_date,
  TRIM(passenger_name) AS passenger_name,
  UPPER(TRIM(booking_class)) AS booking_class,
  CAST(fare_amount AS DECIMAL(10,2)) AS fare_amount,
  TRIM(booking_status) AS booking_status
FROM STREAM(skyheight_bronze.bronze_bookings);

-- 7. SILVER_AIRCRAFT
-- Clean aircraft fleet data
CREATE OR REFRESH STREAMING TABLE skyheight_silver.silver_aircraft (
  CONSTRAINT valid_registration EXPECT (aircraft_registration IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valid_capacity EXPECT (seating_capacity > 0)
)
COMMENT 'Clean aircraft fleet data with validation'
AS
SELECT 
  UPPER(TRIM(aircraft_registration)) AS aircraft_registration,
  TRIM(aircraft_model) AS aircraft_model,
  TRIM(manufacturer) AS manufacturer,
  CAST(seating_capacity AS INT) AS seating_capacity,
  TRIM(aircraft_status) AS aircraft_status,
  TO_DATE(acquisition_date) AS acquisition_date
FROM STREAM(skyheight_bronze.bronze_aircraft);

-- 8. SILVER_AIRPORTS
-- Clean airport data with coordinate validation
CREATE OR REFRESH STREAMING TABLE skyheight_silver.silver_airports (
  CONSTRAINT valid_airport_code EXPECT (airport_code IS NOT NULL AND LENGTH(airport_code) = 3) ON VIOLATION DROP ROW,
  CONSTRAINT valid_coordinates EXPECT (latitude IS NOT NULL AND longitude IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valid_latitude EXPECT (CAST(latitude AS DOUBLE) BETWEEN -90 AND 90),
  CONSTRAINT valid_longitude EXPECT (CAST(longitude AS DOUBLE) BETWEEN -180 AND 180)
)
COMMENT 'Clean airport data with validation'
AS
SELECT 
  UPPER(TRIM(airport_code)) AS airport_code,
  TRIM(airport_name) AS airport_name,
  TRIM(city) AS city,
  TRIM(country) AS country,
  CAST(latitude AS DOUBLE) AS latitude,
  CAST(longitude AS DOUBLE) AS longitude
FROM STREAM(skyheight_bronze.bronze_airports);

-- ============================================================================
-- GOLD LAYER: BUSINESS METRICS & AGGREGATIONS (4 Tables)
-- ============================================================================

-- 9. GOLD_FLIGHT_PERFORMANCE_DAILY
-- Daily operational KPIs and performance metrics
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
ORDER BY flight_date;

-- 10. GOLD_REVENUE_SUMMARY
-- Revenue analytics by booking class, route, and date
CREATE OR REFRESH MATERIALIZED VIEW skyheight_gold.gold_revenue_summary
COMMENT 'Revenue by route, booking class, and date with aggregations'
AS
SELECT 
  b.booking_date,
  f.origin_airport,
  f.destination_airport,
  b.booking_class,
  COUNT(b.booking_id) AS total_bookings,
  SUM(b.fare_amount) AS total_revenue,
  AVG(b.fare_amount) AS avg_fare,
  MIN(b.fare_amount) AS min_fare,
  MAX(b.fare_amount) AS max_fare,
  COUNT(DISTINCT b.passenger_name) AS unique_passengers
FROM skyheight_silver.silver_bookings b
INNER JOIN skyheight_silver.silver_flights f ON b.flight_id = f.flight_id
GROUP BY 
  b.booking_date,
  f.origin_airport,
  f.destination_airport,
  b.booking_class
ORDER BY b.booking_date, total_revenue DESC;

-- 11. GOLD_ROUTE_METRICS
-- Route-level performance metrics
CREATE OR REFRESH MATERIALIZED VIEW skyheight_gold.gold_route_metrics
COMMENT 'Route-level performance: total flights, avg delays, load factor, revenue'
AS
SELECT 
  f.origin_airport,
  f.destination_airport,
  COUNT(f.flight_id) AS total_flights,
  SUM(CASE WHEN f.status = 'Completed' THEN 1 ELSE 0 END) AS completed_flights,
  SUM(CASE WHEN f.is_on_time THEN 1 ELSE 0 END) AS on_time_flights,
  SUM(CASE WHEN f.is_delayed THEN 1 ELSE 0 END) AS delayed_flights,
  AVG(f.delay_minutes) AS avg_delay_minutes,
  -- Revenue metrics (from bookings)
  COALESCE(SUM(b.fare_amount), 0) AS total_revenue,
  COALESCE(AVG(b.fare_amount), 0) AS avg_revenue_per_flight,
  -- Passenger metrics
  SUM(f.passengers_booked) AS total_passengers,
  AVG(f.passengers_booked) AS avg_passengers_per_flight,
  -- Load factor calculation (passengers booked / seating capacity)
  (AVG(f.passengers_booked) / AVG(a.seating_capacity) * 100) AS load_factor_percentage
FROM skyheight_silver.silver_flights f
LEFT JOIN skyheight_silver.silver_bookings b ON f.flight_id = b.flight_id
LEFT JOIN skyheight_silver.silver_aircraft a ON f.aircraft_registration = a.aircraft_registration
GROUP BY f.origin_airport, f.destination_airport
ORDER BY total_revenue DESC;

-- 12. GOLD_AIRCRAFT_UTILIZATION
-- Fleet utilization and performance metrics by aircraft
CREATE OR REFRESH MATERIALIZED VIEW skyheight_gold.gold_aircraft_utilization
COMMENT 'Aircraft fleet utilization and performance metrics'
AS
SELECT 
  a.aircraft_registration,
  a.aircraft_model,
  a.manufacturer,
  a.seating_capacity,
  a.aircraft_status,
  -- Flight metrics
  COUNT(f.flight_id) AS total_flights,
  SUM(CASE WHEN f.status = 'Completed' THEN 1 ELSE 0 END) AS completed_flights,
  SUM(CASE WHEN f.status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_flights,
  SUM(CASE WHEN f.is_delayed THEN 1 ELSE 0 END) AS delayed_flights,
  AVG(f.delay_minutes) AS avg_delay_minutes,
  -- Utilization metrics
  SUM(f.passengers_booked) AS total_passengers,
  AVG(f.passengers_booked) AS avg_passengers_per_flight,
  (AVG(f.passengers_booked) / a.seating_capacity * 100) AS avg_load_factor_percentage,
  -- Revenue metrics (from bookings)
  COALESCE(SUM(b.fare_amount), 0) AS total_revenue,
  COALESCE(AVG(b.fare_amount), 0) AS avg_revenue_per_flight
FROM skyheight_silver.silver_aircraft a
LEFT JOIN skyheight_silver.silver_flights f ON a.aircraft_registration = f.aircraft_registration
LEFT JOIN skyheight_silver.silver_bookings b ON f.flight_id = b.flight_id
GROUP BY 
  a.aircraft_registration,
  a.aircraft_model,
  a.manufacturer,
  a.seating_capacity,
  a.aircraft_status
ORDER BY total_flights DESC;

-- ============================================================================
-- VERIFICATION QUERIES
-- ============================================================================

-- Count records in each layer
SELECT 'Bronze - Flights' AS layer, COUNT(*) AS record_count FROM skyheight_bronze.bronze_flights
UNION ALL
SELECT 'Bronze - Bookings', COUNT(*) FROM skyheight_bronze.bronze_bookings
UNION ALL
SELECT 'Bronze - Aircraft', COUNT(*) FROM skyheight_bronze.bronze_aircraft
UNION ALL
SELECT 'Bronze - Airports', COUNT(*) FROM skyheight_bronze.bronze_airports
UNION ALL
SELECT 'Silver - Flights', COUNT(*) FROM skyheight_silver.silver_flights
UNION ALL
SELECT 'Silver - Bookings', COUNT(*) FROM skyheight_silver.silver_bookings
UNION ALL
SELECT 'Silver - Aircraft', COUNT(*) FROM skyheight_silver.silver_aircraft
UNION ALL
SELECT 'Silver - Airports', COUNT(*) FROM skyheight_silver.silver_airports
UNION ALL
SELECT 'Gold - Flight Performance', COUNT(*) FROM skyheight_gold.gold_flight_performance_daily
UNION ALL
SELECT 'Gold - Revenue Summary', COUNT(*) FROM skyheight_gold.gold_revenue_summary
UNION ALL
SELECT 'Gold - Route Metrics', COUNT(*) FROM skyheight_gold.gold_route_metrics
UNION ALL
SELECT 'Gold - Aircraft Utilization', COUNT(*) FROM skyheight_gold.gold_aircraft_utilization
ORDER BY layer;

-- ============================================================================
-- END OF TRANSFORMATIONS
-- ============================================================================
