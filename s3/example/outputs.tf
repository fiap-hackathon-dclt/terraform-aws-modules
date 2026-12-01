output "bucket_id" {
  description = "Nome do bucket."
  value       = module.s3.bucket_id
}

output "bucket_arn" {
  description = "ARN do bucket."
  value       = module.s3.bucket_arn
}

output "queue_url" {
  description = "URL da fila avisada a cada objeto novo."
  value       = aws_sqs_queue.uploads.id
}
