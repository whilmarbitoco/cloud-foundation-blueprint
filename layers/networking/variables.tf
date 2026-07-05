variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "vpc_mode" {
  description = "VPC mode: 'hub' for central egress/inspection, 'spoke' for workload"
  type        = string
  default     = "spoke"

  validation {
    condition     = contains(["hub", "spoke"], var.vpc_mode)
    error_message = "vpc_mode must be 'hub' or 'spoke'."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
}

variable "nat_subnet_cidrs" {
  description = "CIDR blocks for NAT (public-facing) subnets — hub only"
  type        = list(string)
  default     = []
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private workload subnets"
  type        = list(string)
}

variable "inspection_subnet_cidrs" {
  description = "CIDR blocks for inspection subnets — hub only"
  type        = list(string)
  default     = []
}

variable "enable_flow_logs" {
  description = "Enable VPC flow logs"
  type        = bool
  default     = true
}

variable "flow_logs_retention_days" {
  description = "Retention days for flow logs"
  type        = number
  default     = 30
}

variable "create_transit_gateway" {
  description = "Create a new Transit Gateway (hub only — set to true for hub VPC)"
  type        = bool
  default     = false
}

variable "transit_gateway_id" {
  description = "ID of an existing Transit Gateway to attach this VPC to (spoke only)"
  type        = string
  default     = null
}

variable "tgw_asn" {
  description = "ASN for the Transit Gateway"
  type        = number
  default     = 64512
}

variable "tgw_auto_accept" {
  description = "Auto-accept shared TGW attachments"
  type        = bool
  default     = true
}

variable "tgw_default_route_table_association" {
  description = "Associate attachments with the default TGW route table"
  type        = bool
  default     = false
}

variable "tgw_default_route_table_propagation" {
  description = "Propagate routes to the default TGW route table"
  type        = bool
  default     = false
}

variable "enable_centralized_inspection" {
  description = "Route private subnet traffic through inspection ENI — hub only"
  type        = bool
  default     = false
}

variable "inspection_eni_id" {
  description = "ENI ID for centralized inspection appliance"
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional resource tags"
  type        = map(string)
  default     = {}
}
