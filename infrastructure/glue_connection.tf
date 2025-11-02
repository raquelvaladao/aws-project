resource "aws_secretsmanager_secret" "rds_credentials" {
  name = "rds/contrato/credentials"
}

resource "aws_db_instance" "contrato_rds" {
  identifier        = "contrato-db"
  engine            = "postgres"
  engine_version    = "15"
  instance_class    = "db.t3.micro"
  allocated_storage = 20

  username                      = var.username
  manage_master_user_password   = true
  master_user_secret_kms_key_id = "alias/aws/secretsmanager"

  db_name = "contratodb"

  publicly_accessible = false
  skip_final_snapshot = true

  tags = {
    Environment = "dev"
  }
}

resource "aws_glue_connection" "rds_connection" {
  name = "rds-contrato-connection"

  connection_properties = {
    JDBC_CONNECTION_URL = "jdbc:postgresql://${local.rds_credentials.host}:${local.rds_credentials.port}/${local.rds_credentials.dbname}"
    USERNAME            = local.rds_credentials.username
    PASSWORD            = local.rds_credentials.password
  }

  physical_connection_requirements {
    availability_zone      = aws_db_instance.contrato_rds.availability_zone
    security_group_id_list = []
    subnet_id              = null
  }
}
