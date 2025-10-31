# Storage Module

This module creates storage resources for monitoring and backups:
- S3 bucket for logs and backups with lifecycle policies
- EBS volumes for additional storage
- EBS snapshots for backups
- Data Lifecycle Manager policies
- CloudWatch logs export to S3

## Usage
```hcl
module "storage" {
  source = "./modules/storage"
  
  project_name          = "ec2-monitoring"
  ec2_role_arn         = module.iam.ec2_iam_role_arn
  availability_zones   = ["ap-south-1a", "ap-south-1b"]
  enable_additional_ebs = true
  ebs_volume_count     = 2
  ebs_volume_size      = 20
  enable_ebs_snapshots = true
  enable_dlm_policy    = true
  common_tags          = {
    Environment = "dev"
    Project     = "ec2-monitoring"
  }
}
```