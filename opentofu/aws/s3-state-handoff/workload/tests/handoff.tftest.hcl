variables {
  state_bucket = "spacelift-s3-state-handoff-test"
  state_key    = "demo/terraform.tfstate"
  state_region = "us-east-1"
}

run "seed" {
  command = apply

  assert {
    condition     = output.revision == "v1"
    error_message = "The initial release should be revision v1."
  }
}

run "update" {
  command = apply

  variables {
    revision        = "v2"
    seed_release_id = run.seed.release_id
  }

  assert {
    condition     = output.revision == "v2" && output.release_id == var.seed_release_id
    error_message = "Updating the revision must preserve the original release ID."
  }
}
