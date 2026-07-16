from pyspark import pipelines as dp

@dp.table(
    name="skyheight_bronze.bronze_airports",
    comment="Raw airport data ingested from CSV using Auto Loader"
)
def bronze_airports():
    return (
        spark.readStream.format("cloudFiles")
        .option("cloudFiles.format", "csv")
        .option("header", "true")
        .option("pathGlobFilter", "airports.csv")
        .load("/Volumes/workspace/skyheight_bronze/source_data/")
    )
