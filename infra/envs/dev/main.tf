provider "aws" {
  region = "ap-south-1"
}

module "network" {
  source = "../../modules/network"

  environment = "dev"
  vpc_cidr    = "10.0.0.0/16"
}

module "ecs" {
  source = "../../modules/ecs"

  environment = "dev"
}

module "rds" {
  source = "../../modules/rds"

  environment = "dev"

  db_instance_class = "db.t3.micro"

  backup_retention = 1

  deletion_protection = false
}