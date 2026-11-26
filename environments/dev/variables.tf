variable "repositories" {
  type = list(string)
}

variable "environment" {
  type = string
}

variable "domain_name" {
  type = string
}

variable "jenkins_instance_id" {
  type = string
}

variable "backup_retention_days" {
  type    = number
  default = 1
}

variable "deletion_protection" {
  type    = bool
  default = false
}
