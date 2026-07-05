variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "account_role" {
  description = "Account role classification"
  type        = string
  default     = "dev"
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

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "hub_vpc_cidr" {
  description = "CIDR for the hub VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "hub_nat_subnet_cidrs" {
  description = "CIDRs for hub NAT subnets"
  type        = list(string)
  default     = ["10.0.0.0/28", "10.0.0.16/28"]
}

variable "hub_private_subnet_cidrs" {
  description = "CIDRs for hub private subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "hub_inspection_subnet_cidrs" {
  description = "CIDRs for hub inspection subnets"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "spoke_vpc_cidr" {
  description = "CIDR for the spoke VPC"
  type        = string
  default     = "10.1.0.0/16"
}

variable "spoke_private_subnet_cidrs" {
  description = "CIDRs for spoke private subnets"
  type        = list(string)
  default     = ["10.1.1.0/24", "10.1.2.0/24"]
}

variable "flow_logs_retention_days" {
  description = "Retention for VPC flow logs"
  type        = number
  default     = 30
}

variable "log_retention_days" {
  description = "Retention for CloudWatch logs"
  type        = number
  default     = 30
}

variable "kms_deletion_window" {
  description = "KMS key deletion window in days"
  type        = number
  default     = 30
}

variable "enable_centralized_inspection" {
  description = "Route egress through centralized inspection"
  type        = bool
  default     = false
}

variable "inspection_eni_id" {
  description = "ENI ID for inspection appliance"
  type        = string
  default     = null
}

variable "config_delivery_bucket" {
  description = "S3 bucket for AWS Config delivery"
  type        = string
}

variable "alarm_email" {
  description = "Email for alarm notifications"
  type        = string
  default     = ""
}

variable "cross_account_destination_arn" {
  description = "Cross-account CloudWatch destination ARN"
  type        = string
  default     = null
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

variable "allowed_regions" {
  description = "Allowed AWS regions"
  type        = list(string)
  default     = ["us-east-1", "us-west-2"]
}
