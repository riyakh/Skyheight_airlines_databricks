from pyspark import pipelines as dp
from pyspark.sql import functions as F

@dp.materialized_view(
    name="skyheight_gold.gold_flight_performance_daily",
    comment="Daily on-time performance, delays by cause, and cancellation rates"
)
def gold_flight_performance_daily():
    return (
        spark.read.table("skyheight_silver.silver_flights")
        .groupBy("flight_date")
        .agg(
            F.count("*").alias("total_flights"),
            F.sum(F.when(F.col("status") == "Completed", 1).otherwise(0)).alias("completed_flights"),
            F.sum(F.when(F.col("status") == "Cancelled", 1).otherwise(0)).alias("cancelled_flights"),
            F.sum(F.when(F.col("is_on_time"), 1).otherwise(0)).alias("on_time_flights"),
            F.sum(F.when(F.col("is_delayed"), 1).otherwise(0)).alias("delayed_flights"),
            F.avg("delay_minutes").alias("avg_delay_minutes"),
            F.max("delay_minutes").alias("max_delay_minutes"),
            # Delays by cause
            F.sum(F.when(F.col("delay_cause") == "Weather", 1).otherwise(0)).alias("weather_delays"),
            F.sum(F.when(F.col("delay_cause") == "Technical", 1).otherwise(0)).alias("technical_delays"),
            F.sum(F.when(F.col("delay_cause") == "Air Traffic", 1).otherwise(0)).alias("air_traffic_delays"),
            F.sum(F.when(F.col("delay_cause") == "Crew", 1).otherwise(0)).alias("crew_delays"),
            # Calculated metrics
            (F.sum(F.when(F.col("is_on_time"), 1).otherwise(0)) / F.count("*") * 100).alias("on_time_percentage"),
            (F.sum(F.when(F.col("status") == "Cancelled", 1).otherwise(0)) / F.count("*") * 100).alias("cancellation_rate")
        )
        .orderBy("flight_date")
    )
