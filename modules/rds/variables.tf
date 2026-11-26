variable "environment" {
  description = "Environment name"
  type        = string
}

variable "private_data_subnet_ids" {
  description = "Private data subnet IDs for RDS"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group ID for RDS"
  type        = string
}

variable "db_name" {
  description = "PostgreSQL database name"
  type        = string
  default     = "cloudcampus"
}

variable "username" {
  description = "PostgreSQL master username"
  type        = string
  default     = "cloudcampus"
}

variable "backup_retention_days" {
  type    = number
  default = 1
  validation {
    condition     = var.backup_retention_days >= 1 && var.backup_retention_days <= 35 && floor(var.backup_retention_days) == var.backup_retention_days
    error_message = "Specify a whole number of days between 1 and 35."
  }
}

variable "deletion_protection" {
  type    = bool
  default = false
}
