# Ansible Infrastructure Deployment

This directory contains Ansible playbooks and roles for deploying and configuring the 3-tier application infrastructure.

## Prerequisites

1. **AWS CLI configured** with appropriate permissions
2. **Python 3.8+** with required packages:
   ```bash
   pip install -r requirements.yml
   ```
3. **Ansible installed**:
   ```bash
   pip install ansible
   ```
4. **SSH key pair** configured for EC2 access

## Inventory

The project uses a dynamic inventory script that pulls EC2 instances from AWS based on tags:

### Usage
```bash
# List all instances
./inventory/aws_dynamic_inventory.py --list

# Filter by specific tag values
./inventory/aws_dynamic_inventory.py --list --tag-key Environment --tag-value production

# Filter by region
./inventory/aws_dynamic_inventory.py --list --region us-west-2
```

### Required AWS Tags
- `Environment`: production, staging, development
- `Role`: bastion, backend, frontend, proxy, worker

## Roles

### 1. error-fixing
Fixes common system issues:
- Package management problems
- DNS resolution issues
- Filesystem permissions
- SSH configuration
- Docker conflicts
- Network issues

### 2. docker-compose
Installs and configures Docker and Docker Compose:
- Docker CE installation
- Docker Compose plugin
- User permissions
- Service configuration

### 3. nginx-proxy
Sets up Nginx as reverse proxy:
- Nginx installation and configuration
- SSL/TLS setup with self-signed certificates
- Rate limiting
- Security headers
- Load balancing to backend servers

## Deployment

### Basic Deployment
```bash
# Deploy to all instances
ansible-playbook deploy-infrastructure.yml

# Deploy with specific tags
ansible-playbook deploy-infrastructure.yml --tags "docker,nginx"

# Deploy to specific group
ansible-playbook deploy-infrastructure.yml --limit backend
```

### Advanced Usage
```bash
# Deploy with custom variables
ansible-playbook deploy-infrastructure.yml \
  -e "nginx_server_name=example.com" \
  -e "nginx_enable_ssl=true"

# Dry run
ansible-playbook deploy-infrastructure.yml --check

# Verbose output
ansible-playbook deploy-infrastructure.yml -v
```

## Configuration

### Group Variables
Create `group_vars/` directory for environment-specific variables:

```yaml
# group_vars/production.yml
nginx_server_name: "prod.example.com"
nginx_enable_ssl: true
nginx_ssl_self_signed: false

# group_vars/staging.yml
nginx_server_name: "staging.example.com"
nginx_enable_ssl: true
nginx_ssl_self_signed: true
```

### Host Variables
The dynamic inventory automatically creates host variables from AWS tags:
- `tag_environment`: Environment tag value
- `tag_role`: Role tag value
- `private_ip`: Instance private IP
- `public_ip`: Instance public IP
- `instance_id`: EC2 instance ID

## Security Considerations

1. **IAM Permissions**: Ensure your AWS credentials have:
   - EC2:DescribeInstances
   - EC2:DescribeTags
   - EC2:DescribeRegions

2. **SSH Security**: Use SSH key-based authentication
3. **Network Security**: Configure security groups properly
4. **SSL Certificates**: Replace self-signed certificates with proper ones in production

## Troubleshooting

### Common Issues

1. **Inventory Script Errors**:
   ```bash
   # Test inventory script
   ./inventory/aws_dynamic_inventory.py --list
   ```

2. **SSH Connection Issues**:
   ```bash
   # Test SSH connectivity
   ansible all -m ping
   ```

3. **Permission Issues**:
   ```bash
   # Check AWS credentials
   aws sts get-caller-identity
   ```

### Logs
- Ansible log: `ansible.log`
- Nginx logs: `/var/log/nginx/`
- Docker logs: `docker logs <container>`

## Maintenance

### Regular Tasks
1. Update Ansible collections:
   ```bash
   ansible-galaxy install -r requirements.yml --force
   ```

2. Update dynamic inventory script for new AWS features
3. Review and update security configurations
4. Monitor system health with the health check script

### Health Check
Run the system health check script:
```bash
/usr/local/bin/system-health-check.sh
```
