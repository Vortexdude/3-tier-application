#!/usr/bin/env python3
"""
Dynamic Ansible inventory script that pulls EC2 instances from AWS based on tags.
Requires boto3 and AWS credentials configured.
"""

import json
import sys
import argparse
try:
    import boto3
    from botocore.exceptions import ClientError
except ImportError:
    print("Error: boto3 is required. Install with: pip install boto3")
    sys.exit(1)

def get_ec2_instances(region='us-east-1', tag_key='Environment', tag_value='production'):
    """
    Get EC2 instances filtered by tags and return inventory format
    """
    try:
        ec2 = boto3.client('ec2', region_name=region)
        
        # Filter instances by tag
        response = ec2.describe_instances(
            Filters=[
                {'Name': f'tag:{tag_key}', 'Values': [tag_value]},
                {'Name': 'instance-state-name', 'Values': ['running']}
            ]
        )
        
        inventory = {
            '_meta': {
                'hostvars': {}
            },
            'all': {
                'hosts': [],
                'vars': {
                    'ansible_user': 'ubuntu',
                    'ansible_ssh_common_args': '-o StrictHostKeyChecking=no'
                }
            }
        }
        
        # Group instances by role tag if exists
        role_groups = {}
        
        for reservation in response['Reservations']:
            for instance in reservation['Instances']:
                instance_id = instance['InstanceId']
                private_ip = instance.get('PrivateIpAddress')
                public_ip = instance.get('PublicIpAddress')
                
                if not private_ip:
                    continue
                
                # Get instance tags
                tags = {}
                for tag in instance.get('Tags', []):
                    tags[tag['Key']] = tag['Value']
                
                # Determine which IP to use (prefer public for bastion, private for others)
                ansible_host = public_ip if tags.get('Role') == 'bastion' else private_ip
                
                # Add to all hosts
                inventory['all']['hosts'].append(ansible_host)
                
                # Add host variables
                host_vars = {
                    'ansible_host': ansible_host,
                    'instance_id': instance_id,
                    'private_ip': private_ip,
                    'public_ip': public_ip,
                    'instance_type': instance['InstanceType'],
                    'availability_zone': instance['Placement']['AvailabilityZone']
                }
                
                # Add custom tags as host variables
                for key, value in tags.items():
                    host_vars[f'tag_{key.lower().replace(" ", "_")}'] = value
                
                inventory['_meta']['hostvars'][ansible_host] = host_vars
                
                # Group by Role tag if exists
                role = tags.get('Role', 'ungrouped')
                if role not in inventory:
                    inventory[role] = {'hosts': []}
                inventory[role]['hosts'].append(ansible_host)
                
                # Group by Environment tag
                env = tags.get('Environment', 'unknown')
                if env not in inventory:
                    inventory[env] = {'hosts': []}
                inventory[env]['hosts'].append(ansible_host)
        
        return inventory
        
    except ClientError as e:
        print(f"AWS Error: {e}")
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

def main():
    parser = argparse.ArgumentParser(description='Dynamic AWS EC2 inventory for Ansible')
    parser.add_argument('--list', action='store_true', help='List inventory')
    parser.add_argument('--host', help='Get host variables (not implemented)')
    parser.add_argument('--region', default='us-east-1', help='AWS region')
    parser.add_argument('--tag-key', default='Environment', help='Tag key to filter by')
    parser.add_argument('--tag-value', default='production', help='Tag value to filter by')
    
    args = parser.parse_args()
    
    if args.host:
        print("{}")
        sys.exit(0)
    
    if args.list:
        inventory = get_ec2_instances(args.region, args.tag_key, args.tag_value)
        print(json.dumps(inventory, indent=2))
    else:
        print("Usage: --list or --host <hostname>")
        sys.exit(1)

if __name__ == '__main__':
    main()
