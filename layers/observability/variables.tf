variable "environment" {
  description = "Environment name"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 30
}

variable "kms_key_arn" {
  description = "KMS key ARN for log encryption"
  type        = string
  default     = null
}

variable "metrics_namespace" {
  description = "Custom metrics namespace"
  type        = string
  default     = "Foundation"
}

variable "alarm_email" {
  description = "Email for alarm notifications"
  type        = string
  default     = ""
}

variable "cross_account_destination_arn" {
  description = "Cross-account CloudWatch destination ARN for log aggregation"
  type        = string
  default     = null
}

variable "transit_gateway_id" {
  description = "Transit Gateway ID for TGW-specific alarms"
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional resource tags"
  type        = map(string)
  default     = {}
}
