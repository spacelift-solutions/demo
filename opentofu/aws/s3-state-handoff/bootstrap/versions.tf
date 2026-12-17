terraform {
  required_version = ">= 1.10.6, < 2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region              = var.state_region
  allowed_account_ids = [var.aws_account_id]
}
