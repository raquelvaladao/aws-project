resource "aws_iam_role" "glue_job_role" {
  name = "${var.prefix}-glue-job-contrato-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect    = "Allow",
        Principal = { Service = "glue.amazonaws.com" },
        Action    = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "glue_secrets_access" {
  role = aws_iam_role.glue_job_role.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = aws_secretsmanager_secret.rds_credentials.arn
      }
    ]
  })
}


resource "aws_iam_role_policy" "glue_job_policy" {
  name = "glue-job-contrato-policy"
  role = aws_iam_role.glue_job_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      # S3 acesso
      {
        Effect : "Allow",
        Action : [
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ],
        Resource : [
          "arn:aws:s3:::${aws_s3_bucket.glue_script_bucket.bucket}",
          "arn:aws:s3:::${aws_s3_bucket.glue_script_bucket.bucket}/*",
          "arn:aws:s3:::${aws_s3_bucket.pending_files.bucket}",
          "arn:aws:s3:::${aws_s3_bucket.pending_files.bucket}/*"
        ]
      },

      # Secrets Manager (credencial do RDS)
      {
        Effect : "Allow",
        Action : [
          "secretsmanager:GetSecretValue"
        ],
        Resource : aws_db_instance.contrato_rds.master_user_secret[0].secret_arn
      },

      # Logs do Glue
      {
        Effect : "Allow",
        Action : [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Resource : "*"
      },
      {
        Effect : "Allow",
        Action : [
          "glue:*"
        ],
        Resource : "*"
      }
    ]
  })
}

# connection (rds az)
resource "aws_iam_policy" "glue_ec2_describe_policy" {
  name        = "GlueEC2DescribePolicy"
  description = "Permissões EC2 necessárias para Glue executar DescribeSubnets e outras chamadas de leitura."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeSubnets",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeRouteTables",
          "ec2:DescribeVpcEndpoints",
          "ec2:DescribeVpcs",
          "ec2:CreateNetworkInterface",
          "ec2:DescribeNetworkInterfaces",
          "ec2:DeleteNetworkInterface",
          "ec2:AttachNetworkInterface",
          "ec2:CreateTags",
          "cloudwatch:PutMetricData"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_glue_ec2_describe" {
  role       = "ssc-icmc-glue-job-contrato-role"
  policy_arn = aws_iam_policy.glue_ec2_describe_policy.arn
}


##########################################################
# UPLOAD DO SCRIPT LOCAL PARA S3
##########################################################
resource "aws_s3_bucket" "glue_script_bucket" {
  bucket = "${var.prefix}-glue-script"

  tags = {
    Environment = "dev"
  }
}

resource "aws_s3_object" "glue_script" {
  bucket        = "${var.prefix}-glue-script"
  key           = "scripts/glue_job_contrato.py"
  force_destroy = true

  source = "${path.module}/scripts/glue_job_contrato.py"

  etag = filemd5("${path.module}/scripts/glue_job_contrato.py")
  depends_on = [aws_s3_bucket.glue_script_bucket]
}

resource "aws_glue_job" "contrato_job" {
  name     = "${var.prefix}-contrato-to-s3-job"
  role_arn = aws_iam_role.glue_job_role.arn

  command {
    name            = "glueetl"
    python_version  = "3"
    script_location = "s3://${aws_s3_bucket.glue_script_bucket.bucket}/scripts/glue_job_contrato.py"
  }

  default_arguments = {
    "--SECRET_ARN"                       = aws_secretsmanager_secret.rds_credentials.arn
    "--S3_TARGET"                        = "s3://${aws_s3_bucket.pending_files.bucket}/contratos/"
    "--job-language"                     = "python"
    "--enable-metrics"                   = "true"
    "--enable-continuous-cloudwatch-log" = "true"
  }

  glue_version      = "4.0"
  worker_type       = "G.1X"
  number_of_workers = 2
}

resource "aws_glue_trigger" "contrato_daily" {
  name     = "${var.prefix}-contrato-daily-trigger"
  type     = "SCHEDULED"
  schedule = "cron(0 2 * * ? *)"

  actions {
    job_name = aws_glue_job.contrato_job.name
  }
}