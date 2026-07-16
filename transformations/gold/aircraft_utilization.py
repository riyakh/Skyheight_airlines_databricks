from pyspark import pipelines as dp
from pyspark.sql import functions as F

@dp.materialized_view(
    name="skyheight_gold.gold_aircraft_utilization",
    comment="Aircraft fleet utilization and performance metrics"
)
def gold_aircraft_utilization():
    # Get aircraft and flight data
    aircraft = spark.read.table("skyheight_silver.silver_aircraft").alias("a")
    flights = spark.read.table("skyheight_silver.silver_flights").alias("f")
    bookings = spark.read.table("skyheight_silver.silver_bookings").alias("b")
    
    # Aggregate bookings per flight
    bookings_per_flight = (
        bookings
        .groupBy("flight_id")
        .agg(
            F.count("booking_id").alias("passengers_booked"),
            F.sum("fare_amount").alias("flight_revenue")
        )
    ).alias("bpf")
    
    # Join flights with bookings
    flights_with_bookings = flights.join(bookings_per_flight, F.col("f.flight_id") == F.col("bpf.flight_id"), "left")
    
    # Aggregate by aircraft
    return (
        aircraft
        .join(flights_with_bookings, F.col("a.aircraft_registration") == F.col("f.aircraft_registration"), "left")
        .groupBy(
            F.col("a.aircraft_registration"),
            F.col("a.aircraft_model"),
            F.col("a.seating_capacity"),
            F.col("a.delivery_year"),
            F.col("a.status")
        )
        .agg(
            F.count("f.flight_id").alias("total_flights"),
            F.sum(F.when(F.col("f.status") == "Completed", 1).otherwise(0)).alias("completed_flights"),
            F.sum(F.when(F.col("f.status") == "Cancelled", 1).otherwise(0)).alias("cancelled_flights"),
            F.sum(F.when(F.col("f.is_delayed"), 1).otherwise(0)).alias("delayed_flights"),
            F.avg("f.delay_minutes").alias("avg_delay_minutes"),
            # Utilization metrics
            F.sum("bpf.passengers_booked").alias("total_passengers_carried"),
            F.avg("bpf.passengers_booked").alias("avg_passengers_per_flight"),
            (F.avg("bpf.passengers_booked") / F.first(F.col("a.seating_capacity")) * 100).alias("avg_load_factor_percentage"),
            # Revenue metrics
            F.sum("bpf.flight_revenue").alias("total_revenue"),
            F.avg("bpf.flight_revenue").alias("avg_revenue_per_flight")
        )
        .withColumnRenamed("aircraft_registration", "aircraft_registration")
        .withColumnRenamed("aircraft_model", "aircraft_model")
        .withColumnRenamed("seating_capacity", "seating_capacity")
        .withColumnRenamed("delivery_year", "delivery_year")
        .withColumnRenamed("status", "aircraft_status")
        .orderBy(F.desc("total_flights"))
    )
