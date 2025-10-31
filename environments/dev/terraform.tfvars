project_name = "ec2-monitoring-dev"
aws_region   = "ap-south-1"

# Network
vpc_cidr            = "10.1.0.0/16"
public_subnet_cidrs = ["10.1.1.0/24", "10.1.2.0/24"]
private_subnet_cidrs = ["10.1.3.0/24", "10.1.4.0/24"]
availability_zones  = ["ap-south-1a", "ap-south-1b"]

# EC2
ami_id        = "ami-0f5ee92e2d63afc18"
instance_type = "t3.micro"
key_name      = "dev-keypair"

# Security
ssh_allowed_cidrs = ["10.1.0.0/16", "192.168.1.0/24"]

# Auto Scaling
desired_capacity = 2
min_size         = 1
max_size         = 3

# Monitoring
cpu_threshold    = 75
memory_threshold = 80
disk_threshold   = 85
alert_emails     = ["devops-team@company.com"]