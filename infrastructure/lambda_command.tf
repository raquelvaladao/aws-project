resource "aws_iam_role" "lambda_sqs_reader_role" {
  name = "${var.prefix}-lambda-sqs-reader-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}


resource "aws_iam_policy" "lambda_sqs_reader_policy" {
  name = "${var.prefix}-lambda-sqs-reader-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ]
        Resource = module.sqs.queue_arn
      },

      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_sqs_reader" {
  role       = aws_iam_role.lambda_sqs_reader_role.name
  policy_arn = aws_iam_policy.lambda_sqs_reader_policy.arn
}


resource "aws_lambda_function" "migration_command" {
  function_name = "${var.prefix}-migration-command"
  filename      = "${path.module}/scripts/migration-command/lambda_function.zip"
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.10"

  role = aws_iam_role.lambda_sqs_reader_role.arn

  timeout = 30
}

resource "aws_lambda_event_source_mapping" "sqs_reader_mapping" {
  event_source_arn = module.sqs.queue_arn
  function_name    = aws_lambda_function.migration_command.arn
  batch_size       = 10
  enabled          = true
}
