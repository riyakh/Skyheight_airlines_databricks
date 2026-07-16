from pyspark import pipelines as dp
from pyspark.sql import functions as F

@dp.materialized_view(
    name="skyheight_gold.gold_revenue_summary",
    comment="Revenue by route, booking class, and date with aggregations"
)
def gold_revenue_summary():
    # Join bookings with flights to get route information
    bookings = spark.read.table("skyheight_silver.silver_bookings")
    flights = spark.read.table("skyheight_silver.silver_flights")
    
    return (
        bookings
        .join(flights, "flight_id", "inner")
        .groupBy(
            F.col("booking_date"),
            F.col("origin_airport"),
            F.col("destination_airport"),
            F.col("booking_class")
        )
        .agg(
            F.count("booking_id").alias("total_bookings"),
            F.sum("fare_amount").alias("total_revenue"),
            F.avg("fare_amount").alias("avg_fare"),
            F.min("fare_amount").alias("min_fare"),
            F.max("fare_amount").alias("max_fare"),
            F.countDistinct("passenger_name").alias("unique_passengers")
        )
        .orderBy("booking_date", "total_revenue")
    )
