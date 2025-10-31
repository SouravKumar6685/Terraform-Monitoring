variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where security groups will be created"
  type        = string
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {}
}

variable "ssh_allowed_cidrs" {
  description = "List of CIDR blocks allowed for SSH access"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "monitoring_allowed_cidrs" {
  description = "List of CIDR blocks allowed for monitoring access"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "db_port" {
  description = "Database port for security group rules"
  type        = number
  default     = 3306
}

variable "enable_monitoring_sg" {
  description = "Whether to create monitoring security group"
  type        = bool
  default     = true
}

variable "enable_database_sg" {
  description = "Whether to create database security group"
  type        = bool
  default     = false
}