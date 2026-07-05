variable "environment" {
  description = "Environment name"
  type        = string
}

variable "account_id" {
  description = "AWS account ID"
  type        = string
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "kms_deletion_window" {
  description = "KMS key deletion window in days"
  type        = number
  default     = 30
}

variable "kms_multi_region" {
  description = "Enable multi-region KMS key"
  type        = bool
  default     = false
}

variable "security_hub_enable_default_standards" {
  description = "Enable default Security Hub standards"
  type        = bool
  default     = true
}

variable "security_hub_enable_cis" {
  description = "Subscribe to CIS AWS Foundations Benchmark"
  type        = bool
  default     = true
}

variable "security_hub_enable_pci" {
  description = "Subscribe to PCI DSS standard"
  type        = bool
  default     = false
}

variable "security_hub_enable_nist" {
  description = "Subscribe to NIST 800-53 standard"
  type        = bool
  default     = true
}

variable "config_delivery_bucket" {
  description = "S3 bucket for AWS Config delivery"
  type        = string
}

variable "config_key_prefix" {
  description = "Key prefix for AWS Config delivery"
  type        = string
  default     = "config"
}

variable "config_delivery_frequency" {
  description = "Delivery frequency for AWS Config snapshots"
  type        = string
  default     = "One_Hour"
}

variable "access_analyzer_name" {
  description = "IAM Access Analyzer name to attach archive rules to"
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional resource tags"
  type        = map(string)
  default     = {}
}
