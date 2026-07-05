variable "account_role" {
  description = "Role of this AWS account: prod, stage, dev, shared, sec, logs"
  type        = string
  default     = "dev"
}

variable "tags" {
  description = "Default resource tags"
  type        = map(string)
  default     = {}
}
