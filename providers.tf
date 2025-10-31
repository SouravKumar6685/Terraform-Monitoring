provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project     = "ec2-monitoring"
      Terraform   = "true"
      ManagedBy   = "terraform"
      Environment = "shared"
    }
  }
}

