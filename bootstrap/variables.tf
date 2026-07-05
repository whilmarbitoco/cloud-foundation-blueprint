variable "bucket_name" {
  description = "Name for the S3 state bucket (defaults to terraform-state-<account-id>)"
  type        = string
  default     = null
}

variable "dynamodb_table_name" {
  description = "Name for the DynamoDB state lock table"
  type        = string
  default     = "terraform-state-lock"
}

variable "force_destroy_state_bucket" {
  description = "Allow force destroy of the state bucket"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional resource tags"
  type        = map(string)
  default     = {}
}
