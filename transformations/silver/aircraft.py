from pyspark import pipelines as dp
from pyspark.sql import functions as F

@dp.table(
    name="skyheight_silver.silver_aircraft",
    comment="Clean aircraft fleet data with validation"
)
@dp.expect_or_drop("valid_registration", "aircraft_registration IS NOT NULL")
@dp.expect("valid_seating", "CAST(seating_capacity AS INT) > 0")
@dp.expect("valid_delivery_year", "CAST(delivery_year AS INT) BETWEEN 1950 AND 2030")
def silver_aircraft():
    return (
        spark.readStream.table("skyheight_bronze.bronze_aircraft")
        .withColumn("aircraft_registration", F.upper(F.trim(F.col("aircraft_registration"))))
        .withColumn("aircraft_model", F.trim(F.col("aircraft_model")))
        .withColumn("seating_capacity", F.col("seating_capacity").cast("int"))
        .withColumn("delivery_year", F.col("delivery_year").cast("int"))
        .withColumn("status", F.trim(F.col("status")))
    )
