import sys
import json
import boto3

from awsglue.utils import getResolvedOptions
from awsglue.context import GlueContext
from awsglue.job import Job
from pyspark.context import SparkContext

args = getResolvedOptions(sys.argv, [
    "JOB_NAME",
    "SECRET_ARN",
    "S3_TARGET"
])

sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session

job = Job(glueContext)
job.init(args["JOB_NAME"], args)


print("Loading credentials from Secrets Manager...")

secrets_client = boto3.client("secretsmanager")

secret_value = secrets_client.get_secret_value(
    SecretId=args["SECRET_ARN"]
)

creds = json.loads(secret_value["SecretString"])

host = creds["host"]
port = creds["port"]
dbname = creds["dbname"]
username = creds["username"]
password = creds["password"]

jdbc_url = f"jdbc:postgresql://{host}:{port}/{dbname}"

print(f"Connecting to RDS {host}:{port}/{dbname}")

print("Reading table 'contrato' from PostgreSQL...")

df = (
    spark.read
        .format("jdbc")
        .option("url", jdbc_url)
        .option("dbtable", "public.contrato")
        .option("user", username)
        .option("password", password)
        .option("driver", "org.postgresql.Driver")
        .load()
)

print(f"Read {df.count()} records from contrato.")


s3_target = args["S3_TARGET"]
print(f"Writing data to S3: {s3_target}")

(
    df.write
      .mode("overwrite")
      .parquet(s3_target)
)

print("Write completed successfully.")

job.commit()
