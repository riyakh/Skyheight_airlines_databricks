from pyspark import pipelines as dp
from pyspark.sql import functions as F

@dp.materialized_view(
    name="skyheight_gold.gold_route_metrics",
    comment="Route-level performance: total flights, avg delays, load factor, revenue"
)
def gold_route_metrics():
    # Get flight data
    flights = spark.read.table("skyheight_silver.silver_flights").alias("f")
    bookings = spark.read.table("skyheight_silver.silver_bookings").alias("b")
    aircraft = spark.read.table("skyheight_silver.silver_aircraft").alias("a")
    
    # Aggregate bookings per flight
    bookings_per_flight = (
        bookings
        .groupBy("flight_id")
        .agg(
            F.count("booking_id").alias("passengers_booked"),
            F.sum("fare_amount").alias("flight_revenue")
        )
    ).alias("bpf")
    
    # Join flights with aircraft to get seating capacity
    flights_with_capacity = (
        flights
        .join(aircraft, F.col("f.aircraft_registration") == F.col("a.aircraft_registration"), "left")
        .join(bookings_per_flight, F.col("f.flight_id") == F.col("bpf.flight_id"), "left")
    )
    
    # Aggregate by route
    return (
        flights_with_capacity
        .groupBy(F.col("f.origin_airport"), F.col("f.destination_airport"))
        .agg(
            F.count("f.flight_id").alias("total_flights"),
            F.sum(F.when(F.col("f.status") == "Completed", 1).otherwise(0)).alias("completed_flights"),
            F.avg("f.delay_minutes").alias("avg_delay_minutes"),
            F.sum(F.when(F.col("f.is_on_time"), 1).otherwise(0)).alias("on_time_flights"),
            F.sum(F.when(F.col("f.is_delayed"), 1).otherwise(0)).alias("delayed_flights"),
            # Load factor calculation
            F.sum("bpf.passengers_booked").alias("total_passengers"),
            F.sum("a.seating_capacity").alias("total_capacity"),
            (F.sum("bpf.passengers_booked") / F.sum("a.seating_capacity") * 100).alias("load_factor_percentage"),
            # Revenue
            F.sum("bpf.flight_revenue").alias("total_revenue"),
            F.avg("bpf.flight_revenue").alias("avg_revenue_per_flight")
        )
        .withColumnRenamed("origin_airport", "origin_airport")
        .withColumnRenamed("destination_airport", "destination_airport")
        .orderBy(F.desc("total_flights"))
    )
