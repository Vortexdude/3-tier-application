variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "client_name" {
  description = "Client Name"
  type        = string
}

variable "client_environment" {
  description = "Environment (dev/prod)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "List of public subnet IDs"
  type        = list(string)
}

variable "private_app_subnet_ids" {
  description = "List of private application subnet IDs"
  type        = list(string)
}

variable "private_db_subnet_ids" {
  description = "List of private database subnet IDs"
  type        = list(string)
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

variable "bastion_security_group_ids" {
  description = "Security group IDs for bastion"
  type        = list(string)
  default     = []
}

variable "app_security_group_ids" {
  description = "Security group IDs for application"
  type        = list(string)
  default     = []
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "production"
}

# Database configuration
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
