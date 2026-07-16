from pyspark import pipelines as dp

@dp.table(
    name="skyheight_bronze.bronze_flights",
    comment="Raw flight operations data ingested from CSV using Auto Loader"
)
def bronze_flights():
    return (
        spark.readStream.format("cloudFiles")
        .option("cloudFiles.format", "csv")
        .option("header", "true")
        .option("pathGlobFilter", "flights.csv")
        .load("/Volumes/workspace/skyheight_bronze/source_data/")
    )
