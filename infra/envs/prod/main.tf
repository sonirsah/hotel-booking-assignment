provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = "hotel-booking"
      Environment = "prod"
      ManagedBy   = "terraform"
    }
  }
}

module "network" {
  source = "../../modules/network"

  environment        = "prod"
  vpc_cidr           = "10.10.0.0/16"
  az_count           = 2
  enable_nat_gateway = true
}

module "ecs" {
  source = "../../modules/ecs"

  environment = "prod"
}

module "rds" {
  source = "../../modules/rds"

  environment = "prod"

  vpc_id              = module.network.vpc_id
  subnet_ids          = module.network.private_subnet_ids
  allowed_cidr_blocks = [module.network.vpc_cidr]

  db_instance_class   = "db.t3.medium"
  multi_az            = true
  backup_retention    = 14
  deletion_protection = true
  skip_final_snapshot = false
}

module "backup_bucket" {
  source = "../../modules/backup_bucket"

  environment    = "prod"
  retention_days = 90
}
