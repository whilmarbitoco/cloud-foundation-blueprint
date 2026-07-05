variable "environment" {
  description = "Environment name"
  type        = string
}

variable "owner_team" {
  description = "Team responsible for this environment"
  type        = string
  default     = "platform"
}

variable "cost_center" {
  description = "Cost center identifier"
  type        = string
  default     = "platform-engineering"
}

variable "monthly_budget_limit" {
  description = "Monthly budget limit in USD"
  type        = string
  default     = "1000"
}

variable "budget_alert_email" {
  description = "Email for budget alerts"
  type        = string
}

variable "additional_mandatory_tags" {
  description = "Additional mandatory tags beyond the defaults"
  type        = map(string)
  default     = {}
}

variable "allowed_regions" {
  description = "List of allowed AWS regions (for SCP hints)"
  type        = list(string)
  default     = ["us-east-1", "us-west-2", "eu-west-1"]
}

variable "tags" {
  description = "Additional resource tags"
  type        = map(string)
  default     = {}
}
