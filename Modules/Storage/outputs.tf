output "s3_bucket_id" {
  description = "S3 bucket ID"
  value       = aws_s3_bucket.monitoring_bucket.id
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN"
  value       = aws_s3_bucket.monitoring_bucket.arn
}

output "s3_bucket_name" {
  description = "S3 bucket name"
  value       = aws_s3_bucket.monitoring_bucket.bucket
}

output "ebs_volume_ids" {
  description = "List of EBS volume IDs"
  value       = aws_ebs_volume.additional[*].id
}

output "ebs_snapshot_ids" {
  description = "List of EBS snapshot IDs"
  value       = aws_ebs_snapshot.backup[*].id
}

output "dlm_policy_id" {
  description = "DLM lifecycle policy ID"
  value       = try(aws_dlm_lifecycle_policy.ebs_backup[0].id, null)
}

output "log_export_destination_arn" {
  description = "CloudWatch log destination ARN"
  value       = try(aws_cloudwatch_log_destination.s3_export[0].arn, null)
}