variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {}
}

variable "enable_s3_backup" {
  description = "Whether to enable S3 backup policies"
  type        = bool
  default     = false
}

variable "s3_backup_bucket" {
  description = "S3 bucket name for backups"
  type        = string
  default     = ""
}

variable "additional_policies" {
  description = "List of additional policy ARNs to attach to EC2 role"
  type        = list(string)
  default     = []
}