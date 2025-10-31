# Monitoring Module

This module creates comprehensive monitoring for EC2 instances:
- CloudWatch Alarms for CPU, Memory, Disk, Status Checks
- SNS Topics for alert notifications
- CloudWatch Dashboard for visualization
- Log groups and metric filters
- Custom metrics monitoring

## Usage
```hcl
module "monitoring" {
  source = "./modules/monitoring"
  
  project_name            = "ec2-monitoring"
  autoscaling_group_name = module.ec2.autoscaling_group_name
  load_balancer_arn_suffix = split("/", module.ec2.load_balancer_arn)[3]
  target_group_arn_suffix  = split("/", module.ec2.target_group_arn)[2]
  alert_emails           = ["admin@example.com", "team@example.com"]
  cpu_threshold          = 80
  memory_threshold       = 85
  disk_threshold         = 90
  common_tags            = {
    Environment = "dev"
    Project     = "ec2-monitoring"
  }
}
```