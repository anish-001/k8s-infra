provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "infra-state" {
  bucket = "anish-eks-infra-state-tf"

  tags = {
    Name        = "anish-eks-infra-state-tf"
    Environment = "dev"
    Terraform   = "true"
    CreatedBy   = "terraform"
  }

  lifecycle {
    prevent_destroy = false
  }
}

resource "aws_s3_bucket_versioning" "infra_state_versioning" {
  bucket = aws_s3_bucket.infra-state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "infra_state_encryption" {
  bucket = aws_s3_bucket.infra-state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "infra_state_public_access_block" {
  bucket = aws_s3_bucket.infra-state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_dynamodb_table" "k8s-infra-state-lock" {
  name         = "eks-state-lock"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}
