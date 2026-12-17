output "state_bucket" {
  description = "Versioned S3 bucket storing the workload state."
  value       = aws_s3_bucket.state.id
}

output "state_key" {
  description = "Object key used by both the local seed and the Spacelift stack."
  value       = var.state_key
}

output "state_region" {
  description = "AWS region of the state bucket."
  value       = var.state_region
}
