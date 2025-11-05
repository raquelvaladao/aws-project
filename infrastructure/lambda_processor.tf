resource "aws_iam_role" "lambda_exec" {
  name = "lambda_processa_contratos_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow",
      Principal = {
        Service = "lambda.amazonaws.com"
      },
      Action = "sts:AssumeRole"
    }]
  })
}


resource "aws_iam_role_policy" "lambda_policy" {
  name = "lambda_processa_contratos_policy"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect   = "Allow",
        Action   = ["sns:Publish"],
        Resource = module.sns.topic_arn
      },
      {
        Effect = "Allow",
        Action = [
          "s3:GetObject",
          "s3:DeleteObject",
          "s3:PutObject",
          "s3:ListBucket"
        ],
        Resource = [
          "arn:aws:s3:::${aws_s3_bucket.pending_files.bucket}",
          "arn:aws:s3:::${aws_s3_bucket.pending_files.bucket}/*",
          "arn:aws:s3:::${aws_s3_bucket.processed_files.bucket}",
          "arn:aws:s3:::${aws_s3_bucket.processed_files.bucket}/*"
        ]
      }
    ]
  })
}

resource "aws_lambda_function" "processa_contratos" {
  function_name = "processa_contratos_lambda"
  filename      = "${path.module}/scripts/contract-processor/lambda_function.zip"
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.10"

  role = aws_iam_role.lambda_exec.arn

  environment {
    variables = {
      SNS_TOPIC_ARN    = module.sns.topic_arn
      PROCESSED_BUCKET = aws_s3_bucket.processed_files.bucket
    }
  }
}


resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.processa_contratos.arn
  principal     = "s3.amazonaws.com"
  source_arn    = "arn:aws:s3:::${aws_s3_bucket.pending_files.bucket}"
}


resource "aws_s3_bucket_notification" "s3_trigger" {
  bucket = aws_s3_bucket.pending_files.bucket

  lambda_function {
    lambda_function_arn = aws_lambda_function.processa_contratos.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "contratos/"
  }

  depends_on = [
    aws_lambda_permission.allow_s3
  ]
}
