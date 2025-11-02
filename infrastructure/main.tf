resource "aws_s3_bucket" "pending_files" {
  bucket = "${var.prefix}-pending-files"

  tags = {
    Environment = "dev"
  }
}

resource "aws_s3_bucket" "processed_files" {
  bucket = "${var.prefix}-processed-files"

  tags = {
    Environment = "dev"
  }
}


module "sqs" {
  source  = "terraform-aws-modules/sqs/aws"
  version = ">= 4.0"

  name = "${var.prefix}-migration-command-queue"

  create_queue_policy = false

  tags = {
    Environment = "dev"
  }
}

module "sns" {
  source  = "terraform-aws-modules/sns/aws"
  version = ">= 5.0"

  name = "${var.prefix}-migration-command-topic"

  subscriptions = {
    sqs_subscription = {
      protocol = "sqs"
      endpoint = module.sqs.queue_arn
    }
  }

  tags = {
    Environment = "dev"
  }
}

resource "aws_sqs_queue_policy" "allow_sns_publish" {
  queue_url = module.sqs.queue_url
  policy    = templatefile("${path.module}/policies/sqs-queue-policy.json", {
    SQS_QUEUE_ARN = module.sqs.queue_arn
    SNS_TOPIC_ARN = module.sns.topic_arn
  })
}
