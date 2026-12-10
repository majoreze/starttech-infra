terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    bucket       = "starttech-terraform-state-797260139832-us-east-1"
    key          = "starttech-infra/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}


module "networking" {
  source = "./modules/networking"

  name = "starttech"

  vpc_cidr = "10.0.0.0/16"

  availability_zones = [
    "us-east-1a",
    "us-east-1b"
  ]

  public_subnet_cidrs = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]

  private_subnet_cidrs = [
    "10.0.11.0/24",
    "10.0.12.0/24"
  ]
}

module "eks" {
  source = "./modules/eks"

  cluster_name       = "starttech-cluster"
  kubernetes_version = "1.36"
  node_group_name    = "starttech-node-group"

  private_subnet_ids = module.networking.private_subnet_ids

  endpoint_public_access_cidrs = [
    "92.30.139.124/32",
    "31.94.68.190/32"
  ]

  instance_types = ["t3.medium"]

  desired_size = 2
  min_size     = 2
  max_size     = 3
}

# --------------------------------------------------
# STORAGE MODULE
# --------------------------------------------------

module "storage" {
  source = "./modules/storage"

  bucket_name = var.frontend_bucket_name
  environment = "production"
}

module "database" {
  source = "./modules/database"

  cluster_id                = "starttech-redis"
  node_type                 = "cache.t3.micro"
  vpc_id                    = module.networking.vpc_id
  private_subnet_ids        = module.networking.private_subnet_ids
  allowed_security_group_id = module.eks.cluster_security_group_id
}

# --------------------------------------------------
# CDN MODULE
# --------------------------------------------------

module "cdn" {
  count  = var.alb_origin_domain_name == null ? 0 : 1
  source = "./modules/cdn"

  bucket_arn                  = module.storage.bucket_arn
  bucket_name                 = module.storage.bucket_name
  bucket_regional_domain_name = module.storage.bucket_regional_domain_name
  alb_origin_domain_name      = var.alb_origin_domain_name
  environment                 = "production"
}
