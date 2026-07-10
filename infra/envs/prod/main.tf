provider "aws" {
  region = "ap-south-1"
}

module "network" {
  source = "../../modules/network"

  environment = "prod"
  vpc_cidr    = "10.10.0.0/16"
}

module "ecs" {
  source = "../../modules/ecs"

  environment = "prod"
}

module "rds" {
  source = "../../modules/rds"

  environment = "prod"

  db_instance_class = "db.t3.medium"

  backup_retention = 14

  deletion_protection = true
}
