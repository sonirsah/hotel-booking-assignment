terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Remote state (recommended once the bucket and lock table exist):
  #
  # backend "s3" {
  #   bucket         = "<your-terraform-state-bucket>"
  #   key            = "hotel-booking/prod/terraform.tfstate"
  #   region         = "ap-south-1"
  #   dynamodb_table = "<your-terraform-lock-table>"
  #   encrypt        = true
  # }
}
