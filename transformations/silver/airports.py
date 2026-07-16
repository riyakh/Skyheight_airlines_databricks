from pyspark import pipelines as dp
from pyspark.sql import functions as F

@dp.table(
    name="skyheight_silver.silver_airports",
    comment="Clean airport data with validation"
)
@dp.expect_or_drop("valid_airport_code", "airport_code IS NOT NULL AND length(airport_code) = 3")
@dp.expect_or_drop("valid_coordinates", "latitude IS NOT NULL AND longitude IS NOT NULL")
@dp.expect("valid_latitude", "CAST(latitude AS DOUBLE) BETWEEN -90 AND 90")
@dp.expect("valid_longitude", "CAST(longitude AS DOUBLE) BETWEEN -180 AND 180")
def silver_airports():
    return (
        spark.readStream.table("skyheight_bronze.bronze_airports")
        .withColumn("airport_code", F.upper(F.trim(F.col("airport_code"))))
        .withColumn("airport_name", F.trim(F.col("airport_name")))
        .withColumn("city", F.trim(F.col("city")))
        .withColumn("country", F.trim(F.col("country")))
        .withColumn("latitude", F.col("latitude").cast("double"))
        .withColumn("longitude", F.col("longitude").cast("double"))
    )
