variable "name" {
  description = "Name for the DocumentDB cluster"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the cluster"
  type        = string
}

variable "subnet_ids" {
  description = "List of private subnet IDs for deployment"
  type        = list(string)
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to access DocumentDB (should be restricted)"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "master_username" {
  description = "DocumentDB master username"
  type        = string
  sensitive   = true
}

variable "master_password" {
  description = "DocumentDB master password"
  type        = string
  sensitive   = true
}

variable "instance_class" {
  description = "Instance class for DocumentDB"
  type        = string
  default     = "db.r5.large"
}

variable "instance_count" {
  description = "Number of instances in the cluster"
  type        = number
  default     = 1
}

variable "backup_retention_period" {
  description = "Number of days to retain backups"
  type        = number
  default     = 7
}

variable "preferred_backup_window" {
  description = "Preferred backup window (e.g., 03:00-04:00)"
  type        = string
  default     = "03:00-04:00"
}

variable "kms_key_id" {
  description = "KMS key for encryption at rest"
  type        = string
}

variable "skip_final_snapshot" {
  description = "Whether to skip final snapshot on deletion"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
