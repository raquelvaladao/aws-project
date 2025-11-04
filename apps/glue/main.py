import sys
import json
import boto3
import logging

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
logger = glueContext.get_logger()

job = Job(glueContext)
job.init(args["JOB_NAME"], args)

logger.info("Loading credentials from Secrets Manager...")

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

logger.info(f"Connecting to RDS {host}:{port}/{dbname}")

logger.info("Reading table 'contrato' from PostgreSQL...")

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

count = df.count()
logger.info(f"Read {count} records from contrato.")


########################################
#  ENRIQUECIMENTO DE DADOS #############
########################################


s3_target = args["S3_TARGET"]
logger.info(f"Writing data to S3: {s3_target}")

(
    df.write
      .format("json") \
      .mode("append") \
      .save(s3_target)
)

logger.info("Write completed successfully.")

job.commit()
