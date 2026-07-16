from pyspark import pipelines as dp

@dp.table(
    name="skyheight_bronze.bronze_aircraft",
    comment="Raw aircraft fleet data ingested from CSV using Auto Loader"
)
def bronze_aircraft():
    return (
        spark.readStream.format("cloudFiles")
        .option("cloudFiles.format", "csv")
        .option("header", "true")
        .option("pathGlobFilter", "aircraft.csv")
        .load("/Volumes/workspace/skyheight_bronze/source_data/")
    )
