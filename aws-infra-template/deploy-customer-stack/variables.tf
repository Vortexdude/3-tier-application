variable "client_name" {
  description = "Client name for resource tagging"
  type        = string
}

variable "environment" {
  description = "Environment (dev/staging/production)"
  type        = string
  default     = "staging"
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_app_subnet_cidrs" {
  description = "CIDR blocks for private application subnets"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "private_db_subnet_cidrs" {
  description = "CIDR blocks for private database subnets"
  type        = list(string)
  default     = ["10.0.20.0/24", "10.0.21.0/24"]
}

variable "azs" {
  description = "Availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "key_name" {
  description = "SSH key pair name"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for instances"
  type        = string
  default     = "ami-0c02fb55956c7d316" # Ubuntu 20.04 LTS
}

variable "db_ami_id" {
  description = "AMI ID for database instances"
  type        = string
  default     = "ami-0c02fb55956c7d316" # Ubuntu 20.04 LTS
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "db_instance_type" {
  description = "Database instance type"
  type        = string
  default     = "t3.small"
}

variable "db_instance_count" {
  description = "Number of database instances"
  type        = number
  default     = 1
}

variable "db_root_volume_size" {
  description = "Root volume size for database instances"
  type        = number
  default     = 20
}

variable "db_data_volume_size" {
  description = "Data volume size for database instances"
  type        = number
  default     = 100
}

variable "enable_database_lb" {
  description = "Enable database load balancer"
  type        = bool
  default     = false
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "application_db"
}

variable "db_user" {
  description = "Database user"
  type        = string
  default     = "app_user"
}

variable "db_password" {
  description = "Database password"
  type        = string
  default     = "secure_password"
  sensitive   = true
}

variable "app_instance_count" {
  description = "Number of application instances"
  type        = number
  default     = 2
}

variable "nginx_instance_count" {
  description = "Number of nginx instances"
  type        = number
  default     = 2
}
