# Create subnet group for DocumentDB
resource "aws_docdb_subnet_group" "this" {
  name       = "${var.name}-subnet-group"
  subnet_ids = var.subnet_ids
  tags = merge(var.tags, {
    Name = "${var.name}-subnet-group"
  })
}

# Create parameter group for security hardening
resource "aws_docdb_cluster_parameter_group" "this" {
  family      = var.parameter_group_family
  name        = "${var.name}-cluster-pg"
  description = "DocumentDB cluster parameter group for ${var.name}"

  # Enable audit logging
  parameter {
    name  = "audit_logs"
    value = "enabled"
  }

  # Enable profiler
  parameter {
    name  = "profiler"
    value = "enabled"
  }

  # Set profiler threshold (log slow operations)
  parameter {
    name  = "profiler_threshold_ms"
    value = var.profiler_threshold_ms
  }

  # Enable TLS
  parameter {
    name  = "tls"
    value = "enabled"
  }

  tags = merge(var.tags, {
    Name = "${var.name}-cluster-parameter-group"
  })
}

# Create security group with restricted access
resource "aws_security_group" "docdb_sg" {
  name        = "${var.name}-sg"
  description = "Security group for DocumentDB cluster ${var.name}"
  vpc_id      = var.vpc_id

  # DocumentDB ingress - only from specified sources
  ingress {
    from_port       = 27017
    to_port         = 27017
    protocol        = "tcp"
    cidr_blocks     = var.allowed_cidr_blocks
    security_groups = var.allowed_security_groups
    description     = "DocumentDB access from authorized sources"
  }

  # Restricted egress - only HTTPS for AWS services
  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS outbound for AWS services"
  }

  # DNS resolution
  egress {
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "DNS resolution"
  }

  tags = merge(var.tags, {
    Name = "${var.name}-security-group"
  })
}

# Create DocumentDB cluster with full compliance
resource "aws_docdb_cluster" "this" {
  cluster_identifier = var.name
  engine             = "docdb"
  engine_version     = var.engine_version
  
  # Authentication
  master_username = var.master_username
  master_password = var.master_password
  
  # Network configuration
  db_subnet_group_name   = aws_docdb_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.docdb_sg.id]
  port                   = 27017
  
  # Encryption at rest (required for compliance)
  storage_encrypted = true
  kms_key_id       = var.kms_key_id
  
  # Encryption in transit (required for compliance)
  db_cluster_parameter_group_name = aws_docdb_cluster_parameter_group.this.name
  
  # Backup configuration (PCI DSS requirement)
  backup_retention_period   = max(var.backup_retention_period, 30) # Minimum 30 days for PCI DSS
  preferred_backup_window   = var.preferred_backup_window
  preferred_maintenance_window = var.preferred_maintenance_window
  
  # Final snapshot (required for data protection)
  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.name}-final-snapshot-${formatdate("YYYY-MM-DD-hhmm", timestamp())}"
  
  # Security features
  deletion_protection = var.deletion_protection
  apply_immediately  = var.apply_immediately
  
  # Monitoring and logging (required for compliance)
  enabled_cloudwatch_logs_exports = ["audit", "profiler"]
  
  tags = merge(var.tags, {
    Name        = var.name
    Environment = var.environment
    Compliance  = "CIS-PCI-DSS"
  })

  depends_on = [
    aws_docdb_cluster_parameter_group.this
  ]
}

# Create DocumentDB cluster instances
resource "aws_docdb_cluster_instance" "this" {
  count              = var.instance_count
  identifier         = "${var.name}-${count.index + 1}"
  cluster_identifier = aws_docdb_cluster.this.id
  instance_class     = var.instance_class
  engine             = aws_docdb_cluster.this.engine
  engine_version     = aws_docdb_cluster.this.engine_version
  performance_insights_kms_key_id = var.performance_insights_enabled ? var.performance_insights_kms_key_id : null
  
  # Maintenance
  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  preferred_maintenance_window = var.preferred_maintenance_window
  
  tags = merge(var.tags, {
    Name        = "${var.name}-instance-${count.index + 1}"
    Environment = var.environment
    Compliance  = "CIS-PCI-DSS"
  })
}

# CloudWatch Log Group for audit logs (with retention)
resource "aws_cloudwatch_log_group" "docdb_audit" {
  name              = "/aws/docdb/${var.name}/audit"
  retention_in_days = var.log_retention_days
  kms_key_id       = var.cloudwatch_kms_key_id

  tags = merge(var.tags, {
    Name = "${var.name}-audit-logs"
  })
}

# CloudWatch Log Group for profiler logs (with retention)
resource "aws_cloudwatch_log_group" "docdb_profiler" {
  name              = "/aws/docdb/${var.name}/profiler"
  retention_in_days = var.log_retention_days
  kms_key_id       = var.cloudwatch_kms_key_id

  tags = merge(var.tags, {
    Name = "${var.name}-profiler-logs"
  })
}

# CloudWatch alarms for monitoring
resource "aws_cloudwatch_metric_alarm" "database_cpu" {
  count               = var.enable_cloudwatch_alarms ? var.instance_count : 0
  alarm_name          = "${var.name}-instance-${count.index + 1}-cpu-utilization"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/DocDB"
  period              = "300"
  statistic           = "Average"
  threshold           = var.cpu_alarm_threshold
  alarm_description   = "This metric monitors DocumentDB CPU utilization"
  alarm_actions       = var.alarm_actions

  dimensions = {
    DBInstanceIdentifier = aws_docdb_cluster_instance.this[count.index].identifier
  }

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "database_connections" {
  count               = var.enable_cloudwatch_alarms ? 1 : 0
  alarm_name          = "${var.name}-cluster-connection-count"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/DocDB"
  period              = "300"
  statistic           = "Average"
  threshold           = var.connection_alarm_threshold
  alarm_description   = "This metric monitors DocumentDB connection count"
  alarm_actions       = var.alarm_actions

  dimensions = {
    DBClusterIdentifier = aws_docdb_cluster.this.cluster_identifier
  }

  tags = var.tags
}