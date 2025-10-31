# S3 Bucket for Logs and Backups
resource "aws_s3_bucket" "monitoring_bucket" {
  bucket = "${var.project_name}-monitoring-${random_id.bucket_suffix.hex}"

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-monitoring-bucket"
    }
  )
}

# Random suffix for bucket name
resource "random_id" "bucket_suffix" {
  byte_length = 8
}

# S3 Bucket Versioning
resource "aws_s3_bucket_versioning" "monitoring_bucket" {
  bucket = aws_s3_bucket.monitoring_bucket.id

  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Disabled"
  }
}

# S3 Bucket Server Side Encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "monitoring_bucket" {
  bucket = aws_s3_bucket.monitoring_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# S3 Bucket Lifecycle Configuration
resource "aws_s3_bucket_lifecycle_configuration" "monitoring_bucket" {
  bucket = aws_s3_bucket.monitoring_bucket.id

  rule {
    id     = "log_retention"
    status = "Enabled"

    transition {
      days          = var.transition_to_ia_days
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = var.transition_to_glacier_days
      storage_class = "GLACIER"
    }

    expiration {
      days = var.log_expiration_days
    }

    filter {
      prefix = "logs/"
    }
  }

  rule {
    id     = "backup_retention"
    status = "Enabled"

    transition {
      days          = var.backup_transition_to_ia_days
      storage_class = "STANDARD_IA"
    }

    expiration {
      days = var.backup_expiration_days
    }

    filter {
      prefix = "backups/"
    }
  }
}

# S3 Bucket Policy for CloudWatch Logs
resource "aws_s3_bucket_policy" "monitoring_bucket" {
  bucket = aws_s3_bucket.monitoring_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "logs.${data.aws_region.current.name}.amazonaws.com"
        }
        Action = [
          "s3:GetBucketAcl",
          "s3:PutObject"
        ]
        Resource = [
          aws_s3_bucket.monitoring_bucket.arn,
          "${aws_s3_bucket.monitoring_bucket.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Principal = {
          AWS = var.ec2_role_arn
        }
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.monitoring_bucket.arn,
          "${aws_s3_bucket.monitoring_bucket.arn}/*"
        ]
      }
    ]
  })
}

# EBS Volume for Additional Storage
resource "aws_ebs_volume" "additional" {
  count = var.enable_additional_ebs ? var.ebs_volume_count : 0

  availability_zone = element(var.availability_zones, count.index % length(var.availability_zones))
  size              = var.ebs_volume_size
  type              = var.ebs_volume_type
  encrypted         = true
  kms_key_id        = var.kms_key_id
  snapshot_id       = var.ebs_snapshot_id

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-ebs-volume-${count.index + 1}"
    }
  )
}

# EBS Snapshot for Backup
resource "aws_ebs_snapshot" "backup" {
  count = var.enable_ebs_snapshots ? var.ebs_volume_count : 0

  volume_id   = aws_ebs_volume.additional[count.index].id
  description = "Automated backup snapshot for ${var.project_name}"

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-snapshot-${count.index + 1}"
    }
  )
}

# EBS Snapshot Lifecycle Policy
resource "aws_dlm_lifecycle_policy" "ebs_backup" {
  count = var.enable_dlm_policy ? 1 : 0

  description        = "DLM policy for EBS backups"
  execution_role_arn = aws_iam_role.dlm_lifecycle_role[0].arn
  state              = "ENABLED"

  policy_details {
    resource_types = ["VOLUME"]

    schedule {
      name = "DailyBackups"

      create_rule {
        interval      = 24
        interval_unit = "HOURS"
        times         = ["23:45"]
      }

      retain_rule {
        count = var.dlm_retention_count
      }

      tags_to_add = {
        SnapshotCreator = "DLM"
        Project         = var.project_name
      }

      copy_tags = true
    }

    target_tags = {
      Backup = "true"
    }
  }

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-dlm-policy"
    }
  )
}

# IAM Role for DLM
resource "aws_iam_role" "dlm_lifecycle_role" {
  count = var.enable_dlm_policy ? 1 : 0

  name = "${var.project_name}-dlm-lifecycle-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "dlm.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-dlm-role"
    }
  )
}

# IAM Policy for DLM
resource "aws_iam_role_policy" "dlm_lifecycle" {
  count = var.enable_dlm_policy ? 1 : 0

  name = "${var.project_name}-dlm-lifecycle-policy"
  role = aws_iam_role.dlm_lifecycle_role[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:CreateSnapshot",
          "ec2:CreateSnapshots",
          "ec2:DeleteSnapshot",
          "ec2:DescribeVolumes",
          "ec2:DescribeSnapshots"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = ["ec2:CreateTags"]
        Resource = "arn:aws:ec2:*::snapshot/*"
      }
    ]
  })
}

# CloudWatch Logs to S3 Export (Optional)
resource "aws_cloudwatch_log_destination" "s3_export" {
  count = var.enable_log_export ? 1 : 0

  name       = "${var.project_name}-s3-export"
  role_arn   = aws_iam_role.log_export_role[0].arn
  target_arn = aws_s3_bucket.monitoring_bucket.arn
}

# IAM Role for Log Export
resource "aws_iam_role" "log_export_role" {
  count = var.enable_log_export ? 1 : 0

  name = "${var.project_name}-log-export-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "logs.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    var.common_tags,
    {
      Name = "${var.project_name}-log-export-role"
    }
  )
}

# Get current region
data "aws_region" "current" {}