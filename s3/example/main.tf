data "aws_caller_identity" "current" {}

locals {
  bucket_name = "${var.name}-${data.aws_caller_identity.current.account_id}"
}

resource "aws_sqs_queue" "uploads" {
  name                    = "${var.name}-uploads"
  sqs_managed_sse_enabled = true
}

# O S3 testa a fila ao configurar a notificação: a permissão precisa existir antes.
data "aws_iam_policy_document" "s3_to_sqs" {
  statement {
    effect    = "Allow"
    actions   = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.uploads.arn]

    principals {
      type        = "Service"
      identifiers = ["s3.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = ["arn:aws:s3:::${local.bucket_name}"]
    }
  }
}

resource "aws_sqs_queue_policy" "uploads" {
  queue_url = aws_sqs_queue.uploads.id
  policy    = data.aws_iam_policy_document.s3_to_sqs.json
}

module "s3" {
  source = "../"

  bucket_name   = local.bucket_name
  force_destroy = true

  expiration_days = 30

  notification_queues = [
    { queue_arn = aws_sqs_queue.uploads.arn, filter_suffix = ".json" },
  ]

  tags = {
    Environment = "example"
    ManagedBy   = "terraform"
  }

  depends_on = [aws_sqs_queue_policy.uploads]
}
