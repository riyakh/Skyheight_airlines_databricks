from pyspark import pipelines as dp
from pyspark.sql import functions as F

@dp.table(
    name="skyheight_silver.silver_flights",
    comment="Clean flight operations data with proper timestamp types and calculated delay indicators"
)
@dp.expect_or_drop("valid_flight_id", "flight_id IS NOT NULL")
@dp.expect_or_drop("valid_airports", "origin_airport IS NOT NULL AND destination_airport IS NOT NULL")
@dp.expect("valid_delay", "delay_minutes >= 0 OR delay_minutes IS NULL")
def silver_flights():
    return (
        spark.readStream.table("skyheight_bronze.bronze_flights")
        .withColumn("flight_id", F.trim(F.col("flight_id")))
        .withColumn("flight_number", F.trim(F.col("flight_number")))
        .withColumn("flight_date", F.to_date(F.col("flight_date")))
        .withColumn("origin_airport", F.upper(F.trim(F.col("origin_airport"))))
        .withColumn("destination_airport", F.upper(F.trim(F.col("destination_airport"))))
        .withColumn("aircraft_registration", F.upper(F.trim(F.col("aircraft_registration"))))
        .withColumn("scheduled_departure", F.to_timestamp(F.col("scheduled_departure")))
        .withColumn("actual_departure", F.to_timestamp(F.col("actual_departure")))
        .withColumn("scheduled_arrival", F.to_timestamp(F.col("scheduled_arrival")))
        .withColumn("actual_arrival", F.to_timestamp(F.col("actual_arrival")))
        .withColumn("delay_minutes", F.col("delay_minutes").cast("int"))
        .withColumn("delay_cause", F.trim(F.col("delay_cause")))
        .withColumn("status", F.trim(F.col("status")))
        .withColumn("is_delayed", F.when(F.col("delay_minutes") > 15, True).otherwise(False))
        .withColumn("is_on_time", F.when(F.col("delay_minutes") <= 15, True).otherwise(False))
    )
