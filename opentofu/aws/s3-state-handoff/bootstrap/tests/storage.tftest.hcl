mock_provider "aws" {
  mock_resource "aws_s3_bucket" {
    defaults = {
      arn = "arn:aws:s3:::spacelift-s3-state-handoff-test"
    }
  }
}

variables {
  aws_account_id = "123456789012"
  state_bucket   = "spacelift-s3-state-handoff-test"
  state_key      = "demo/terraform.tfstate"
  state_region   = "us-east-1"
}

run "versioned_private_state_bucket" {
  command = apply

  assert {
    condition = (
      aws_s3_bucket_public_access_block.state.block_public_acls &&
      aws_s3_bucket_public_access_block.state.block_public_policy &&
      aws_s3_bucket_public_access_block.state.ignore_public_acls &&
      aws_s3_bucket_public_access_block.state.restrict_public_buckets &&
      one(aws_s3_bucket_versioning.state.versioning_configuration).status == "Enabled" &&
      !aws_s3_bucket.state.force_destroy
    )
    error_message = "The bucket must block public access, preserve versions, and reject deletion while it holds state."
  }

  assert {
    condition = (
      one(one(aws_s3_bucket_server_side_encryption_configuration.state.rule).apply_server_side_encryption_by_default).sse_algorithm == "AES256" &&
      jsondecode(aws_s3_bucket_policy.state.policy).Statement[0].Effect == "Deny" &&
      jsondecode(aws_s3_bucket_policy.state.policy).Statement[0].Condition.Bool["aws:SecureTransport"] == "false"
    )
    error_message = "The bucket must encrypt objects and deny requests made without TLS."
  }
}
