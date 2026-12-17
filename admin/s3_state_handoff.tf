locals {
  s3_state_handoff_account_id = split(":", var.role_arn)[4]
  s3_state_handoff_region     = "us-east-1"
  s3_state_handoff_bucket     = "spacelift-s3-state-handoff-${local.s3_state_handoff_account_id}"
  s3_state_handoff_key        = "demo/terraform.tfstate"
}

variable "s3_state_handoff_branch" {
  description = "Branch containing both S3 state handoff projects."
  type        = string
  default     = "main"
}

module "s3_state_handoff_storage" {
  source  = "spacelift.io/spacelift-solutions/stacks-module/spacelift"
  version = "3.3.0"

  name              = "s3-state-handoff-storage"
  description       = "Create the private, versioned S3 bucket for the state handoff demo."
  repository_name   = "demo"
  repository_branch = var.s3_state_handoff_branch
  project_root      = "opentofu/aws/s3-state-handoff/bootstrap"
  space_id          = spacelift_space.aws_opentofu.id
  worker_pool_id    = spacelift_worker_pool.aws_ec2_asg.id
  workflow_tool     = "OPEN_TOFU"
  tf_version        = "1.10.6"
  manage_state      = true
  auto_deploy       = false

  aws_integration = {
    enabled = true
    id      = spacelift_aws_integration.demo.id
  }

  environment_variables = {
    TF_VAR_aws_account_id = { value = local.s3_state_handoff_account_id }
    TF_VAR_state_bucket   = { value = local.s3_state_handoff_bucket }
    TF_VAR_state_key      = { value = local.s3_state_handoff_key }
    TF_VAR_state_region   = { value = local.s3_state_handoff_region }
  }
}

module "s3_state_handoff_workload" {
  source  = "spacelift.io/spacelift-solutions/stacks-module/spacelift"
  version = "3.3.0"

  name              = "s3-state-handoff-workload"
  description       = "Read existing OpenTofu state and write updates to our S3 bucket."
  repository_name   = "demo"
  repository_branch = var.s3_state_handoff_branch
  project_root      = "opentofu/aws/s3-state-handoff/workload"
  space_id          = spacelift_space.aws_opentofu.id
  worker_pool_id    = spacelift_worker_pool.aws_ec2_asg.id
  workflow_tool     = "OPEN_TOFU"
  tf_version        = "1.10.6"
  manage_state      = false
  auto_deploy       = false

  aws_integration = {
    enabled = true
    id      = spacelift_aws_integration.demo.id
  }

  environment_variables = {
    TF_VAR_state_bucket = { value = local.s3_state_handoff_bucket }
    TF_VAR_state_key    = { value = local.s3_state_handoff_key }
    TF_VAR_state_region = { value = local.s3_state_handoff_region }
  }
}
