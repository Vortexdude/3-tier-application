terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  
  backend "s3" {
    # Configure backend variables in terraform.tfvars
    # bucket     = "terraform-state-${var.client_name}-${var.environment}"
    # key        = "infrastructure/terraform.tfstate"
    # region     = var.aws_region
    # encrypt    = true
    # dynamodb_table = "terraform-locks-${var.client_name}-${var.environment}"
  }
}

provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Client     = var.client_name
      Environment = var.environment
      Project    = "3-tier-application"
      ManagedBy  = "terraform"
    }
  }
}

# -------------------
# VPC Module
# -------------------
module "vpc" {
  source = "../../aws-infra-modules/vpc"

  client_name                = var.client_name
  vpc_cidr                  = var.vpc_cidr
  public_subnet_cidrs       = var.public_subnet_cidrs
  private_app_subnet_cidrs  = var.private_app_subnet_cidrs
  private_db_subnet_cidrs   = var.private_db_subnet_cidrs
  azs                       = var.azs
  enable_dns_hostnames      = true
  enable_dns_support        = true
}

# -------------------
# EC2 Module
# -------------------
module "ec2" {
  source = "../../aws-infra-modules/ec2"

  client_name               = var.client_name
  environment               = var.environment
  vpc_id                    = module.vpc.vpc_id
  public_subnet_ids         = module.vpc.public_subnet_ids
  private_app_subnet_ids    = module.vpc.private_app_subnet_ids
  private_db_subnet_ids     = module.vpc.private_db_subnet_ids
  key_name                  = var.key_name
  ami_id                    = var.ami_id
  db_ami_id                 = var.db_ami_id
  instance_type             = var.instance_type
  db_instance_type          = var.db_instance_type
  bastion_security_group_ids = [module.ec2.bastion_security_group_id]
  app_security_group_ids    = [module.ec2.app_security_group_id]
  db_instance_count         = var.db_instance_count
  db_root_volume_size       = var.db_root_volume_size
  db_data_volume_size       = var.db_data_volume_size
  enable_database_lb        = var.enable_database_lb
  db_name                   = var.db_name
  db_user                   = var.db_user
  db_password               = var.db_password
}

# -------------------
# Outputs
# -------------------
output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "bastion_public_ip" {
  description = "Bastion host public IP"
  value       = module.ec2.bastion_public_ip
}

output "app_private_ips" {
  description = "Application server private IPs"
  value       = module.ec2.app_private_ips
}

output "database_private_ips" {
  description = "Database server private IPs"
  value       = module.ec2.database_private_ips
}

output "nginx_load_balancer_dns" {
  description = "Nginx load balancer DNS name"
  value       = module.ec2.nginx_load_balancer_dns
}

output "database_load_balancer_dns" {
  description = "Database load balancer DNS name"
  value       = module.ec2.database_load_balancer_dns
}
