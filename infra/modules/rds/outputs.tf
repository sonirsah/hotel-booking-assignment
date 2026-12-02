output "endpoint" {
  description = "Connection endpoint of the PostgreSQL instance."
  value       = aws_db_instance.postgres.endpoint
}

output "security_group_id" {
  description = "Security group attached to the database."
  value       = aws_security_group.postgres.id
}

output "master_user_secret_arn" {
  description = "Secrets Manager ARN holding the generated master credentials."
  value       = aws_db_instance.postgres.master_user_secret[0].secret_arn
}
