output "bucket_name" {
  description = "Name of the S3 bucket that stores database dumps."
  value       = aws_s3_bucket.backups.id
}

output "bucket_arn" {
  description = "ARN of the S3 bucket that stores database dumps."
  value       = aws_s3_bucket.backups.arn
}
