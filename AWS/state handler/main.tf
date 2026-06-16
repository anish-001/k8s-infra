provider "aws" {
    region = "us-east-1"

}

resource "aws_s3_bucket" "k8s-infra-state" {
    bucket = "k8s-infra-state"

    tags = {
        Name = "k8s-infra-state"
    }

    lifecycle {
        prevent_destroy = false
    }   

}

resource "aws_s3_bucket_versioning" "k8s-infra-state-versioning" {
    bucket = aws_s3_bucket.k8s-infra-state.id
    versioning_configuration {
        status = "Enabled"
    }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "k8s-infra-state-encryption" {
    bucket = aws_s3_bucket.k8s-infra-state.id

    rule {
        apply_server_side_encryption_by_default {
            sse_algorithm = "AES256"
        }
    }
}

resource "aws_dynamodb_table" "k8s-infra-state-lock" {
    name = "k8s-infra-state-lock"
    billing_mode = "PAY_PER_REQUEST"


    attribute {
        name = "LockID"
        type = "S"
    }

    hash_key = "LockID"
}

