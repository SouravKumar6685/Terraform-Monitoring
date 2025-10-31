# VPC Module

This module creates a complete VPC setup with:
- VPC with DNS support
- Public and Private subnets across multiple AZs
- Internet Gateway for public subnets
- NAT Gateway for private subnets
- Route tables and associations

## Usage
```hcl
module "vpc" {
  source = "./modules/vpc"
  
  project_name          = "ec2-monitoring"
  vpc_cidr             = "10.0.0.0/16"
  public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnet_cidrs = ["10.0.3.0/24", "10.0.4.0/24"]
  availability_zones   = ["ap-south-1a", "ap-south-1b"]
  common_tags          = {
    Environment = "dev"
    Project     = "ec2-monitoring"
  }
}