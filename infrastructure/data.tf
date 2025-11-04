data "aws_secretsmanager_secret_version" "rds_credentials" {
  secret_id = aws_db_instance.contrato_rds.master_user_secret[0].secret_arn
}

data "aws_secretsmanager_secret_version" "rds_master_secret" {
  secret_id = aws_db_instance.contrato_rds.master_user_secret[0].secret_arn
}
