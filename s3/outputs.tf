output "bucket_id" {
  description = "Nome do bucket."
  value       = aws_s3_bucket.main.id
}

output "bucket_arn" {
  description = "ARN do bucket. Use em policies IAM que precisem escopar o acesso."
  value       = aws_s3_bucket.main.arn
}

output "bucket_regional_domain_name" {
  description = "Endereço regional do bucket."
  value       = aws_s3_bucket.main.bucket_regional_domain_name
}
