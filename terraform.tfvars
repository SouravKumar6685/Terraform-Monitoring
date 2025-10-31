# AWS Configuration
aws_region = "ap-south-1"
project_name = "ec2-monitoring"

# Global Tags
global_tags = {
  Environment   = "dev"
  Project       = "ec2-monitoring"
  Terraform     = "true"
  ManagedBy     = "terraform"
  Owner         = "devops-team"
  CostCenter    = "tech-001"
  BusinessUnit  = "engineering"
}

# Network Configuration (Example - override in environments)
vpc_cidr = "10.0.0.0/16"
public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.3.0/24", "10.0.4.0/24"]
availability_zones = ["ap-south-1a", "ap-south-1b"]

# EC2 Configuration
ami_id = "ami-0f5ee92e2d63afc18"  # Amazon Linux 2
instance_type = "t3.micro"
key_name = "ec2-monitoring-key"

# Security Configuration
ssh_allowed_cidrs = ["10.0.0.0/16", "192.168.1.0/24"]

# Auto Scaling Configuration
desired_capacity = 2
min_size = 1
max_size = 4

# Monitoring Configuration
cpu_threshold = 80
memory_threshold = 85
disk_threshold = 90
alert_emails = ["admin@company.com"]

# Storage Configuration
enable_s3_backup = true
enable_ebs_snapshots = true
log_retention_days = 30

# Cost Optimization
enable_spot_instances = false
enable_auto_scaling_policies = true