variable "environment" {
  description = "Environment name, used for naming and tagging (for example dev or prod)."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "az_count" {
  description = "Number of availability zones to spread subnets across."
  type        = number
  default     = 2
}

variable "enable_nat_gateway" {
  description = "Create a single NAT gateway so private subnets have outbound internet access."
  type        = bool
  default     = false
}
