output "cluster_identifier" {
  description = "DocumentDB cluster identifier"
  value       = aws_docdb_cluster.this.cluster_identifier
}

output "cluster_endpoint" {
  description = "DocumentDB cluster endpoint"
  value       = aws_docdb_cluster.this.endpoint
}

output "cluster_reader_endpoint" {
  description = "DocumentDB cluster reader endpoint"
  value       = aws_docdb_cluster.this.reader_endpoint
}

output "cluster_port" {
  description = "DocumentDB cluster port"
  value       = aws_docdb_cluster.this.port
}

output "cluster_resource_id" {
  description = "DocumentDB cluster resource ID"
  value       = aws_docdb_cluster.this.cluster_resource_id
}

output "cluster_arn" {
  description = "DocumentDB cluster ARN"
  value       = aws_docdb_cluster.this.arn
}

output "cluster_hosted_zone_id" {
  description = "DocumentDB cluster hosted zone ID"
  value       = aws_docdb_cluster.this.hosted_zone_id
}

output "security_group_id" {
  description = "Security group ID for DocumentDB cluster"
  value       = aws_security_group.docdb_sg.id
}

output "subnet_group_name" {
  description = "DocumentDB subnet group name"
  value       = aws_docdb_subnet_group.this.name
}

output "parameter_group_name" {
  description = "DocumentDB parameter group name"
  value       = aws_docdb_cluster_parameter_group.this.name
}

output "instance_identifiers" {
  description = "List of DocumentDB instance identifiers"
  value       = aws_docdb_cluster_instance.this[*].identifier
}

output "instance_endpoints" {
  description = "List of DocumentDB instance endpoints"
  value       = aws_docdb_cluster_instance.this[*].endpoint
}

output "cloudwatch_log_groups" {
  description = "CloudWatch log group names"
  value = {
    audit    = aws_cloudwatch_log_group.docdb_audit.name
    profiler = aws_cloudwatch_log_group.docdb_profiler.name
  }
}