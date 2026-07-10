resource "aws_db_instance" "postgres" {
  identifier = "${var.environment}-postgres"

  engine = "postgres"

  instance_class = var.db_instance_class

  allocated_storage = 20

  username = "admin"

  password = "Password123!"

  skip_final_snapshot = true

  publicly_accessible = false

  backup_retention_period = var.backup_retention

  deletion_protection = var.deletion_protection
}