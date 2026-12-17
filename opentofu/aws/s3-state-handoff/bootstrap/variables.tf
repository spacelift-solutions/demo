variable "aws_account_id" {
  description = "AWS sandbox account allowed to host these demo resources."
  type        = string

  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "Use the 12-digit AWS sandbox account ID."
  }
}

variable "state_bucket" {
  description = "Name of the dedicated state bucket."
  type        = string
}

variable "state_key" {
  description = "Key of the state file in the demo state bucket."
  type        = string
}

variable "state_region" {
  description = "AWS region in which to create the demo state bucket."
  type        = string
}
