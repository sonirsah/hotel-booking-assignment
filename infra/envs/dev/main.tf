provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = "hotel-booking"
      Environment = "dev"
      ManagedBy   = "terraform"
    }
  }
}

module "network" {
  source = "../../modules/network"

  environment        = "dev"
  vpc_cidr           = "10.0.0.0/16"
  az_count           = 2
  enable_nat_gateway = false
}

module "ecs" {
  source = "../../modules/ecs"

  environment = "dev"
}

module "rds" {
  source = "../../modules/rds"

  environment = "dev"

  vpc_id              = module.network.vpc_id
  subnet_ids          = module.network.private_subnet_ids
  allowed_cidr_blocks = [module.network.vpc_cidr]

  db_instance_class   = "db.t3.micro"
  multi_az            = false
  backup_retention    = 1
  deletion_protection = false
  skip_final_snapshot = true
}

module "backup_bucket" {
  source = "../../modules/backup_bucket"

  environment    = "dev"
  retention_days = 7
}
