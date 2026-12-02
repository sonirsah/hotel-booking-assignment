variable "environment" {
  description = "Environment name, used for naming and tagging."
  type        = string
}

variable "vpc_id" {
  description = "VPC the database security group is created in."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for the DB subnet group (at least two AZs)."
  type        = list(string)
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to connect to PostgreSQL on port 5432."
  type        = list(string)
  default     = []
}

variable "db_instance_class" {
  description = "RDS instance class."
  type        = string
}

variable "engine_version" {
  description = "PostgreSQL engine version (major version selects the latest minor)."
  type        = string
  default     = "16"
}

variable "allocated_storage" {
  description = "Initial storage in GiB."
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Upper limit in GiB for storage autoscaling."
  type        = number
  default     = 100
}

variable "db_name" {
  description = "Name of the initial database."
  type        = string
  default     = "hotel_db"
}

variable "master_username" {
  description = "Master username (the name admin is reserved by RDS for PostgreSQL)."
  type        = string
  default     = "dbadmin"
}

variable "multi_az" {
  description = "Run a standby in a second availability zone."
  type        = bool
  default     = false
}

variable "backup_retention" {
  description = "Days to keep automated backups."
  type        = number
}

variable "deletion_protection" {
  description = "Prevent accidental deletion of the instance."
  type        = bool
}

variable "skip_final_snapshot" {
  description = "Skip the final snapshot when the instance is destroyed."
  type        = bool
  default     = false
}

variable "alarm_actions" {
  description = "ARNs (for example an SNS topic) notified when an alarm fires."
  type        = list(string)
  default     = []
}
