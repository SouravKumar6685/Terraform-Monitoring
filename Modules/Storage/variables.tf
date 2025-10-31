variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "common_tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {}
}

variable "ec2_role_arn" {
  description = "EC2 IAM role ARN for S3 access"
  type        = string
  default     = ""
}

variable "enable_versioning" {
  description = "Enable S3 bucket versioning"
  type        = bool
  default     = true
}

variable "log_expiration_days" {
  description = "Number of days before logs expire"
  type        = number
  default     = 365
}

variable "backup_expiration_days" {
  description = "Number of days before backups expire"
  type        = number
  default     = 730
}

variable "transition_to_ia_days" {
  description = "Number of days before transitioning to STANDARD_IA"
  type        = number
  default     = 30
}

variable "transition_to_glacier_days" {
  description = "Number of days before transitioning to GLACIER"
  type        = number
  default     = 60
}

variable "backup_transition_to_ia_days" {
  description = "Number of days before backups transition to STANDARD_IA"
  type        = number
  default     = 90
}

variable "enable_additional_ebs" {
  description = "Enable additional EBS volumes"
  type        = bool
  default     = false
}

variable "ebs_volume_count" {
  description = "Number of EBS volumes to create"
  type        = number
  default     = 2
}

variable "ebs_volume_size" {
  description = "Size of EBS volumes in GB"
  type        = number
  default     = 20
}

variable "ebs_volume_type" {
  description = "Type of EBS volumes"
  type        = string
  default     = "gp3"
}

variable "ebs_snapshot_id" {
  description = "Snapshot ID to restore EBS volumes from"
  type        = string
  default     = null
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = []
}

variable "kms_key_id" {
  description = "KMS key ID for encryption"
  type        = string
  default     = null
}

variable "enable_ebs_snapshots" {
  description = "Enable EBS snapshots"
  type        = bool
  default     = false
}

variable "enable_dlm_policy" {
  description = "Enable Data Lifecycle Manager policy"
  type        = bool
  default     = false
}

variable "dlm_retention_count" {
  description = "Number of snapshots to retain in DLM policy"
  type        = number
  default     = 7
}

variable "enable_log_export" {
  description = "Enable CloudWatch logs export to S3"
  type        = bool
  default     = false
}