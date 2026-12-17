terraform {
  required_version = ">= 1.10.6, < 2.0"

  backend "s3" {
    bucket       = var.state_bucket
    key          = var.state_key
    region       = var.state_region
    encrypt      = true
    use_lockfile = true
  }
}

variable "state_bucket" {
  description = "Existing S3 bucket that owns this stack's state."
  type        = string
}

variable "state_key" {
  description = "Key of the existing state file in the S3 bucket."
  type        = string
}

variable "state_region" {
  description = "AWS region of the state bucket."
  type        = string
}

variable "revision" {
  description = "Change this value to record an update in S3 without provisioning cloud resources."
  type        = string
  default     = "v1"
}

resource "terraform_data" "release" {
  input = var.revision
}

output "release_id" {
  description = "Stable ID proving that both runners operated on the same resource."
  value       = terraform_data.release.id
}

output "revision" {
  description = "Revision recorded by the last apply."
  value       = terraform_data.release.output
}
