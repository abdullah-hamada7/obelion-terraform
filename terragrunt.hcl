# ./terragrunt.hcl

# ---------------------------------------------------------------------------------------------------------------------
# 1. GENERATE AWS PROVIDER FOR LOCALSTACK
# ---------------------------------------------------------------------------------------------------------------------
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.80.0"
    }
  }
}

provider "aws" {
  region                      = "us-east-1"
  
  # Fake credentials for LocalStack
  access_key                  = "test"
  secret_key                  = "test"

  # Skip validation checks that usually check for real AWS
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  # MAGIC SECTION: Point everything to your Docker Container
  endpoints {
    ec2            = "http://localhost:4566"
    rds            = "http://localhost:4566"
    iam            = "http://localhost:4566"
    sts            = "http://localhost:4566"
    s3             = "http://localhost:4566"
    sns            = "http://localhost:4566"
    cloudwatch     = "http://localhost:4566"
  }

  s3_use_path_style = true
}
EOF
}

# ---------------------------------------------------------------------------------------------------------------------
# 2. STATE MANAGEMENT (SIMPLIFIED FOR LOCALSTACK)
# ---------------------------------------------------------------------------------------------------------------------
# Trying to use S3 backend on LocalStack with Terragrunt can be buggy 
# because Terragrunt's internal Go client tries to reach real AWS.
# For this assessment, switch to a LOCAL backend. It's safer and easier.

remote_state {
  backend = "local"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
  config = {
    path = "${path_relative_to_include()}/terraform.tfstate"
  }
}

# ---------------------------------------------------------------------------------------------------------------------
# 3. GLOBAL PARAMETERS
# ---------------------------------------------------------------------------------------------------------------------
inputs = {
  aws_region = "us-east-1"
}
