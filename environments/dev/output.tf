output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "load_balancer_dns_name" {
  description = "Application Load Balancer DNS name"
  value       = module.ec2.load_balancer_dns_name
}

output "autoscaling_group_name" {
  description = "Auto Scaling Group name"
  value       = module.ec2.autoscaling_group_name
}

output "s3_bucket_name" {
  description = "S3 bucket name for logs and backups"
  value       = module.storage.s3_bucket_name
}

output "cloudwatch_dashboard_url" {
  description = "CloudWatch Dashboard URL"
  value       = "https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${var.project_name}-dashboard"
}

output "sns_topic_arn" {
  description = "SNS topic ARN for alerts"
  value       = module.monitoring.sns_topic_arn
}

output "instance_count" {
  description = "Number of EC2 instances"
  value       = var.desired_capacity
}

output "ssh_access_info" {
  description = "SSH access information"
  value       = "Use Session Manager or SSH from allowed CIDRs: ${join(", ", var.ssh_allowed_cidrs)}"
}

output "monitoring_alerts" {
  description = "Monitoring alert thresholds"
  value       = {
    cpu_threshold    = "${var.cpu_threshold}%"
    memory_threshold = "${var.memory_threshold}%"
    disk_threshold   = "${var.disk_threshold}%"
    alert_emails     = var.alert_emails
  }
}