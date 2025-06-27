# AWS DocumentDB Compliant Terraform Module

This Terraform module creates an AWS DocumentDB cluster that is compliant with AWS CIS Benchmark, PCI DSS, and security best practices.

## Features

### Security Compliance
-  **Encryption at Rest**: Uses KMS encryption for data storage
-  **Encryption in Transit**: TLS enabled via parameter group
-  **Network Security**: Restricted security groups with minimal required access
-  **Deletion Protection**: Prevents accidental cluster deletion
-  **Final Snapshots**: Always creates final snapshot before deletion

### Monitoring & Logging
-  **Audit Logging**: Comprehensive audit trail
-  **Profiler Logging**: Performance monitoring and slow query logging
-  **CloudWatch Integration**: Centralized log management with retention
-  **Performance Monitoring**: Enhanced monitoring with CloudWatch alarms
-  **Alerting**: CPU and connection monitoring with configurable thresholds

### Backup & Recovery
-  **Extended Retention**: Minimum 30-day backup retention for PCI DSS compliance
-  **Automated Backups**: Configurable backup windows
-  **Point-in-Time Recovery**: Enabled by default

### Compliance Standards
- **AWS CIS Benchmark**: Database security controls
- **PCI DSS**: Data protection and monitoring requirements
- **SOC 2**: Logging and access controls

## Usage

```hcl
module "documentdb" {
  source = "./path-to-this-module"

  name        = "my-docdb-cluster"
  environment = "production"
  
  vpc_id     = "vpc-12345678"
  subnet_ids = ["subnet-12345678", "subnet-87654321"]
  
  allowed_cidr_blocks    = ["10.0.0.0/8"]
  allowed_security_groups = ["sg-12345678"]
  
  master_username = "admin"
  master_password = "secure-password-here"
  
  kms_key_id = "arn:aws:kms:region:account:key/key-id"
  
  instance_count = 3
  instance_class = "db.r5.large"
  
  backup_retention_period = 30
  
  tags = {
    Environment = "production"
    Team        = "platform"
    Compliance  = "pci-dss"
  }
}
```

## Required Variables

| Variable | Description | Type |
|----------|-------------|------|
| `name` | Name of the DocumentDB cluster | `string` |
| `vpc_id` | VPC ID where DocumentDB will be created | `string` |
| `subnet_ids` | List of subnet IDs for DocumentDB subnet group | `list(string)` |
| `master_username` | Master username for DocumentDB cluster | `string` |
| `master_password` | Master password for DocumentDB cluster | `string` |
| `kms_key_id` | KMS key ID for DocumentDB encryption | `string` |

## Important Security Notes

1. **Network Access**: Configure `allowed_cidr_blocks` and `allowed_security_groups` to restrict access to only necessary sources
2. **KMS Keys**: Use customer-managed KMS keys for enhanced security
3. **Passwords**: Use strong passwords and consider using AWS Secrets Manager
4. **Monitoring**: Enable CloudWatch alarms and review logs regularly
5. **Updates**: Keep engine version updated for security patches

## Compliance Checklist

- [ ] KMS keys are customer-managed
- [ ] Network access is restricted to minimum required
- [ ] Strong authentication credentials are used
- [ ] CloudWatch alarms are configured with appropriate thresholds
- [ ] Log retention meets organizational requirements
- [ ] Backup retention meets compliance requirements (minimum 30 days)
- [ ] Deletion protection is enabled in production

## Outputs

The module provides comprehensive outputs including cluster endpoints, security group IDs, and monitoring resources for integration with other infrastructure components.