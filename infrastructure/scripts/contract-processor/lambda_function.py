import json
import boto3
import logging
import os
from datetime import datetime

logger = logging.getLogger()
logger.setLevel(logging.INFO)

s3 = boto3.client("s3")
sns = boto3.client("sns")

SNS_TOPIC_ARN = os.environ["SNS_TOPIC_ARN"]
PROCESSED_BUCKET = os.environ["PROCESSED_BUCKET"]

def lambda_handler(event, context):
    logger.info("Lambda iniciado:")
    logger.info(json.dumps(event))

    record = event["Records"][0]
    src_bucket = record["s3"]["bucket"]["name"]
    src_key = record["s3"]["object"]["key"]

    logger.info(f"Arquivo recebido: s3://{src_bucket}/{src_key}")

    obj = s3.get_object(Bucket=src_bucket, Key=src_key)
    content = obj["Body"].read().decode("utf-8")

    lines = [l.strip() for l in content.split("\n") if l.strip()]
    logger.info(f"{len(lines)} linhas encontradas no arquivo.")

    registros = []

    for line in lines:
        try:
            item_json = json.loads(line)
        except Exception as e:
            logger.error(f"Erro ao parsear linha: {line}")
            continue

        registros.append(item_json)

        sns.publish(
            TopicArn=SNS_TOPIC_ARN,
            Message=json.dumps(item_json),
            Subject=f"Contrato {item_json.get('numero_contrato', '')}"
        )

    logger.info(f"Foram enviadas {len(registros)} mensagens ao SNS.")

    processed_payload = {
        "registros": registros,
        "total_registros": len(registros),
        "processed_at": datetime.utcnow().isoformat() + "Z",
        "source_file": src_key
    }

    dest_key = src_key.replace("pending", "processed").replace(".jsonl", "") \
               + f"-processed-{datetime.utcnow().strftime('%Y%m%d%H%M%S')}.json"

    s3.put_object(
        Bucket=PROCESSED_BUCKET,
        Key=dest_key,
        Body=json.dumps(processed_payload, indent=2),
        ContentType="application/json"
    )

    logger.info(f"Arquivo agregado salvo em: s3://{PROCESSED_BUCKET}/{dest_key}")

    s3.delete_object(Bucket=src_bucket, Key=src_key)
    logger.info("Arquivo original removido.")

    return {
        "status": "ok",
        "sns_messages_sent": len(registros),
        "processed_file": f"s3://{PROCESSED_BUCKET}/{dest_key}"
    }
