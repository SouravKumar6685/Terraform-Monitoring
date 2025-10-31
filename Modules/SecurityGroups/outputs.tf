output "alb_security_group_id" {
  description = "Security Group ID for ALB"
  value       = aws_security_group.alb.id
}

output "ec2_security_group_id" {
  description = "Security Group ID for EC2 instances"
  value       = aws_security_group.ec2.id
}

output "monitoring_security_group_id" {
  description = "Security Group ID for monitoring"
  value       = aws_security_group.monitoring.id
}

output "database_security_group_id" {
  description = "Security Group ID for database"
  value       = aws_security_group.database.id
}

output "all_security_groups" {
  description = "Map of all security groups"
  value = {
    alb        = aws_security_group.alb.id
    ec2        = aws_security_group.ec2.id
    monitoring = aws_security_group.monitoring.id
    database   = aws_security_group.database.id
  }
}