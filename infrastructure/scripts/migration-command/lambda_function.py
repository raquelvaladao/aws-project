import json
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event, context):
    logger.info("SQS Event recebido:")
    logger.info(json.dumps(event))

    for record in event["Records"]:
        body = record["body"]

        try:
            sns_envelope = json.loads(body)
        except:
            logger.error(f"Mensagem inválida no SQS: {body}")
            continue

        message_raw = sns_envelope.get("Message")

        try:
            message_json = json.loads(message_raw)
        except:
            logger.error(f"Falha ao parsear Message: {message_raw}")
            continue

        logger.info("✅ Mensagem processada:")
        logger.info(json.dumps(message_json, indent=2))

    return {"status": "ok"}
