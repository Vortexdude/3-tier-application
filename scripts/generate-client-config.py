#!/usr/bin/env python3
"""
Script to generate client-specific Terraform and Ansible configurations
based on the client-configs.yml file.
"""

import yaml
import sys
import os
from pathlib import Path

def load_client_configs():
    """Load client configurations from YAML file."""
    config_file = Path(__file__).parent.parent / "customer-environments" / "client-configs.yml"
    with open(config_file, 'r') as f:
        return yaml.safe_load(f)

def generate_terraform_tfvars(client_name, environment, config):
    """Generate terraform.tfvars file for specific client and environment."""
    tfvars_content = f"""# Auto-generated Terraform variables for {client_name} - {environment}
# Generated on: {yaml.timestamp.Timestamp.now()}

# Required Parameters
client_name = "{client_name}"
environment = "{environment}"
aws_region  = "{config['aws_region']}"
key_name    = "ssh-key-{client_name}-{environment}"

# Network Configuration
vpc_cidr                 = "{config['vpc_cidr']}"
public_subnet_cidrs      = ["{config['vpc_cidr'].split('.')[0]}.{config['vpc_cidr'].split('.')[1]}.1.0/24", "{config['vpc_cidr'].split('.')[0]}.{config['vpc_cidr'].split('.')[1]}.2.0/24"]
private_app_subnet_cidrs = ["{config['vpc_cidr'].split('.')[0]}.{config['vpc_cidr'].split('.')[1]}.10.0/24", "{config['vpc_cidr'].split('.')[0]}.{config['vpc_cidr'].split('.')[1]}.11.0/24"]
private_db_subnet_cidrs  = ["{config['vpc_cidr'].split('.')[0]}.{config['vpc_cidr'].split('.')[1]}.20.0/24", "{config['vpc_cidr'].split('.')[0]}.{config['vpc_cidr'].split('.')[1]}.21.0/24"]
azs                      = ["{config['aws_region']}a", "{config['aws_region']}b"]

# Instance Configuration
instance_type             = "{config['instance_types']['web']}"
db_instance_type          = "{config['instance_types']['database']}"
app_instance_count        = {config['scaling']['app_min']}
nginx_instance_count      = {config['scaling']['web_min']}
db_instance_count         = {config['scaling']['database_min']}

# Database Configuration
db_name         = "{client_name}_{environment}_db"
db_user         = "{client_name}_user"
db_password     = "CHANGE_ME_SECURE_PASSWORD_{environment.upper()}"
db_root_volume_size = {config['database']['storage_size'] // 10}
db_data_volume_size = {config['database']['storage_size']}
enable_database_lb = {str(config['database']['multi_az']).lower()}

# Tags
tags = {{
"""
    
    # Add tags
    for key, value in config['tags'].items():
        tfvars_content += f'    "{key}" = "{value}"\n'
    
    tfvars_content += "}\n"
    return tfvars_content

def generate_ansible_vars(client_name, environment, config):
    """Generate Ansible variables for specific client and environment."""
    ansible_vars = f"""---
# Auto-generated Ansible variables for {client_name} - {environment}
# Generated on: {yaml.timestamp.Timestamp.now()}

# Client and Environment
client_name: "{client_name}"
environment: "{environment}"

# Database Configuration
db_name: "{client_name}_{environment}_db"
db_user: "{client_name}_user"
db_password: "{{ vault_db_password }}"

# Nginx Configuration
nginx_server_name: "{{ hostvars[inventory_hostname].public_ip | default(ansible_default_ipv4.address) }}"
nginx_enable_ssl: {str(config['security']['ssl_enabled']).lower()}
nginx_ssl_self_signed: {str(config['security'].get('ssl_self_signed', True)).lower()}
"""
    
    if config['security'].get('ssl_certificate_arn'):
        ansible_vars += f'nginx_ssl_certificate_arn: "{config["security"]["ssl_certificate_arn"]}"\n'
    
    ansible_vars += f"""
# Application Configuration
app_port: 8080
api_port: 8081
app_instance_count: {config['scaling']['app_min']}

# Monitoring
enable_monitoring: {str(config['monitoring']['cloudwatch_enabled']).lower()}
enable_logging: {str(config['monitoring']['cloudwatch_enabled']).lower()}
logs_retention: {config['monitoring']['logs_retention']}

# Backup Configuration
backup_retention_days: {config['database']['backup_retention']}
enable_backups: true

# Security
waf_enabled: {str(config['security'].get('waf_enabled', False)).lower()}

# Tags
client_tags:
"""
    
    # Add tags
    for key, value in config['tags'].items():
        ansible_vars += f'  {key}: "{value}"\n'
    
    return ansible_vars

def generate_client_configs(client_name=None, environment=None):
    """Generate configurations for specific client/environment or all."""
    configs = load_client_configs()
    
    if client_name and environment:
        # Generate for specific client and environment
        if client_name not in configs:
            print(f"Client '{client_name}' not found in configurations")
            return
        
        if environment not in configs[client_name]:
            print(f"Environment '{environment}' not found for client '{client_name}'")
            return
        
        config = configs[client_name][environment]
        
        # Create directories
        base_dir = Path(__file__).parent.parent
        tf_dir = base_dir / "aws-infra-template" / "deploy-customer-stack" / "client-configs" / client_name
        ansible_dir = base_dir / "ansible" / "group_vars" / "client-configs"
        
        tf_dir.mkdir(parents=True, exist_ok=True)
        ansible_dir.mkdir(parents=True, exist_ok=True)
        
        # Generate Terraform tfvars
        tfvars_file = tf_dir / f"{environment}.tfvars"
        with open(tfvars_file, 'w') as f:
            f.write(generate_terraform_tfvars(client_name, environment, config))
        
        # Generate Ansible vars
        ansible_file = ansible_dir / f"{client_name}_{environment}.yml"
        with open(ansible_file, 'w') as f:
            f.write(generate_ansible_vars(client_name, environment, config))
        
        print(f"Generated configurations for {client_name} - {environment}")
        print(f"  Terraform: {tfvars_file}")
        print(f"  Ansible: {ansible_file}")
        
    else:
        # List available clients and environments
        print("Available client configurations:")
        for client, envs in configs.items():
            print(f"  {client}:")
            for env in envs.keys():
                print(f"    - {env}")

def main():
    """Main function."""
    if len(sys.argv) == 1:
        generate_client_configs()
    elif len(sys.argv) == 3:
        client_name = sys.argv[1]
        environment = sys.argv[2]
        generate_client_configs(client_name, environment)
    else:
        print("Usage:")
        print("  python generate-client-config.py                    # List available configurations")
        print("  python generate-client-config.py <client> <env>    # Generate specific configuration")
        sys.exit(1)

if __name__ == "__main__":
    main()
