from pyspark import pipelines as dp
from pyspark.sql import functions as F

@dp.table(
    name="skyheight_silver.silver_bookings",
    comment="Clean booking data with proper date types and validated fare amounts"
)
@dp.expect_or_drop("valid_booking_id", "booking_id IS NOT NULL")
@dp.expect_or_drop("valid_flight_id", "flight_id IS NOT NULL")
@dp.expect_or_drop("valid_fare", "fare_amount > 0")
def silver_bookings():
    return (
        spark.readStream.table("skyheight_bronze.bronze_bookings")
        .withColumn("booking_id", F.trim(F.col("booking_id")))
        .withColumn("flight_id", F.trim(F.col("flight_id")))
        .withColumn("flight_number", F.trim(F.col("flight_number")))
        .withColumn("booking_date", F.to_date(F.col("booking_date")))
        .withColumn("passenger_name", F.trim(F.col("passenger_name")))
        .withColumn("booking_class", F.upper(F.trim(F.col("booking_class"))))
        .withColumn("fare_amount", F.col("fare_amount").cast("decimal(10,2)"))
        .withColumn("booking_status", F.trim(F.col("booking_status")))
    )
