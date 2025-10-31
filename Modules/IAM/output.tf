output "ec2_iam_role_name" {
  description = "IAM role name for EC2 instances"
  value       = aws_iam_role.ec2_role.name
}

output "ec2_iam_role_arn" {
  description = "IAM role ARN for EC2 instances"
  value       = aws_iam_role.ec2_role.arn
}

output "ec2_instance_profile_name" {
  description = "IAM instance profile name for EC2"
  value       = aws_iam_instance_profile.ec2_instance_profile.name
}

output "ec2_instance_profile_arn" {
  description = "IAM instance profile ARN for EC2"
  value       = aws_iam_instance_profile.ec2_instance_profile.arn
}

output "cloudwatch_agent_policy_arn" {
  description = "CloudWatch agent policy ARN"
  value       = aws_iam_policy.cloudwatch_agent_policy.arn
}

output "ssm_policy_arn" {
  description = "SSM policy ARN"
  value       = aws_iam_policy.ssm_policy.arn
}