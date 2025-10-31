# S3 Backend for Terraform State
terraform {
  backend "s3" {
    bucket         = "ec2-monitoring-tfstate-dev"
    key            = "dev/terraform.tfstate"
    region         = "ap-south-1"
    encrypt        = true
    dynamodb_table = "ec2-monitoring-tfstate-lock-dev"
  }
}

# DynamoDB for state locking
resource "aws_dynamodb_table" "terraform_state_lock" {
  name           = "ec2-monitoring-tfstate-lock-dev"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Name        = "Terraform State Lock Table"
    Environment = "dev"
    Project     = var.project_name
  }
}