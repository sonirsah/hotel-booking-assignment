variable "environment" {
  description = "Environment name, used for naming."
  type        = string
}

variable "retention_days" {
  description = "Days before backup objects (and old versions) expire."
  type        = number
  default     = 30
}
