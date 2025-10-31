# Provider Configuration
terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket = "ec2-monitoring-tfstate-dev"
    key    = "dev/terraform.tfstate"
    region = "ap-south-1"
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = "dev"
      Project     = var.project_name
      Terraform   = "true"
      Owner       = "devops-team"
    }
  }
}

# Local variables for dev environment
locals {
  common_tags = {
    Environment = "dev"
    Project     = var.project_name
    Terraform   = "true"
    Owner       = "devops-team"
    CostCenter  = "dev-001"
  }
}

# VPC Module
module "vpc" {
  source = "../../Modules/VPC"

  project_name          = var.project_name
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
  common_tags          = local.common_tags
}

# Security Groups Module
module "security_groups" {
  source = "../../modules/security-groups"

  project_name             = var.project_name
  vpc_id                  = module.vpc.vpc_id
  ssh_allowed_cidrs       = var.ssh_allowed_cidrs
  monitoring_allowed_cidrs = [var.vpc_cidr]
  common_tags             = local.common_tags
  enable_monitoring_sg    = true
  enable_database_sg      = false
}

# IAM Module
module "iam" {
  source = "../../Modules/IAM"

  project_name      = var.project_name
  common_tags      = local.common_tags
  enable_s3_backup = true
  s3_backup_bucket = module.storage.s3_bucket_name
}

# EC2 Module
module "ec2" {
  source = "../../Modules/EC2"

  project_name               = var.project_name
  ami_id                    = var.ami_id
  instance_type             = var.instance_type
  key_name                  = var.key_name
  subnet_ids                = module.vpc.private_subnet_ids
  public_subnet_ids         = module.vpc.public_subnet_ids
  vpc_id                    = module.vpc.vpc_id
  security_group_id         = module.security_groups.ec2_security_group_id
  alb_security_group_id     = module.security_groups.alb_security_group_id
  iam_instance_profile_name = module.iam.ec2_instance_profile_name
  desired_capacity          = var.desired_capacity
  min_size                  = var.min_size
  max_size                  = var.max_size
  associate_public_ip       = false
  common_tags               = local.common_tags
  availability_zones        = var.availability_zones

  cloudwatch_agent_config = jsonencode({
    "metrics" = {
      "metrics_collected" = {
        "cpu" = {
          "measurement" : ["cpu_usage_idle", "cpu_usage_user", "cpu_usage_system"],
          "metrics_collection_interval" : 60,
          "resources" : ["*"],
          "totalcpu" : false
        }
        "mem" = {
          "measurement" : ["mem_used_percent"],
          "metrics_collection_interval" : 60
        }
        "disk" = {
          "measurement" : ["disk_used_percent"],
          "metrics_collection_interval" : 60,
          "resources" : ["/"]
        }
        "net" = {
          "measurement" : ["net_packets_recv", "net_packets_sent"],
          "metrics_collection_interval" : 60
        }
      },
      "append_dimensions" = {
        "AutoScalingGroupName" = "${var.project_name}-asg",
        "ImageId"              = var.ami_id,
        "InstanceId"           = "$${aws:InstanceId}",
        "InstanceType"         = "$${aws:InstanceType}"
      }
    },
    "logs" = {
      "logs_collected" = {
        "files" = {
          "collect_list" = [
            {
              "file_path" : "/var/log/messages",
              "log_group_name" : "/aws/ec2/${var.project_name}/system",
              "log_stream_name" : "{instance_id}"
            },
            {
              "file_path" : "/var/log/cloud-init-output.log",
              "log_group_name" : "/aws/ec2/${var.project_name}/cloud-init",
              "log_stream_name" : "{instance_id}"
            }
          ]
        }
      }
    }
  })
}

# Storage Module
module "storage" {
  source = "../../modules/storage"

  project_name          = var.project_name
  ec2_role_arn         = module.iam.ec2_iam_role_arn
  availability_zones   = var.availability_zones
  common_tags          = local.common_tags
  enable_additional_ebs = false
  enable_ebs_snapshots = true
  enable_dlm_policy    = true
  dlm_retention_count  = 7
}

# Monitoring Module
module "monitoring" {
  source = "../../modules/monitoring"

  project_name            = var.project_name
  autoscaling_group_name = module.ec2.autoscaling_group_name
  load_balancer_arn_suffix = split("/", module.ec2.load_balancer_arn)[1]
  target_group_arn_suffix  = split("/", module.ec2.target_group_arn)[1]
  alert_emails           = var.alert_emails
  cpu_threshold          = var.cpu_threshold
  memory_threshold       = var.memory_threshold
  disk_threshold         = var.disk_threshold
  common_tags            = local.common_tags
  aws_region             = var.aws_region
  enable_http_health_check = true
}