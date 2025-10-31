variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "autoscaling_group_name" {
  description = "Name of the Auto Scaling Group"
  type        = string
}

variable "instance_id" {
  description = "EC2 instance ID for detailed monitoring"
  type        = string
  default     = ""
}

variable "load_balancer_arn_suffix" {
  description = "Load Balancer ARN suffix"
  type        = string
  default     = ""
}

variable "target_group_arn_suffix" {
  description = "Target Group ARN suffix"
  type        = string
  default     = ""
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {}
}

variable "cpu_threshold" {
  description = "CPU utilization threshold for alarms"
  type        = number
  default     = 80
}

variable "memory_threshold" {
  description = "Memory utilization threshold for alarms"
  type        = number
  default     = 80
}

variable "disk_threshold" {
  description = "Disk utilization threshold for alarms"
  type        = number
  default     = 85
}

variable "alert_emails" {
  description = "List of email addresses for alerts"
  type        = list(string)
  default     = []
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 30
}

variable "enable_http_health_check" {
  description = "Enable HTTP health check alarms"
  type        = bool
  default     = true
}

variable "disk_device" {
  description = "Disk device name for monitoring"
  type        = string
  default     = "xvda1"
}

variable "disk_fstype" {
  description = "Disk filesystem type"
  type        = string
  default     = "xfs"
}

variable "disk_path" {
  description = "Disk mount path"
  type        = string
  default     = "/"
}