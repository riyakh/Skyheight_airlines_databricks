from pyspark import pipelines as dp

@dp.table(
    name="skyheight_bronze.bronze_bookings",
    comment="Raw booking data ingested from CSV using Auto Loader"
)
def bronze_bookings():
    return (
        spark.readStream.format("cloudFiles")
        .option("cloudFiles.format", "csv")
        .option("header", "true")
        .option("pathGlobFilter", "bookings.csv")
        .load("/Volumes/workspace/skyheight_bronze/source_data/")
    )
