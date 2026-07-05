terraform {
  backend "s3" {
    bucket         = "terraform-state-example"
    key            = "foundation/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = local.default_tags
  }
}

locals {
  env          = var.environment
  default_tags = {
    Project     = "cloud-foundation-blueprint"
    Environment = local.env
    ManagedBy   = "terraform"
    Owner       = var.owner_team
    CostCenter  = var.cost_center
  }
}

# Foundation — account context
module "foundation" {
  source = "../foundation"

  account_role = var.account_role
  tags         = local.default_tags
}

# Networking — hub VPC
module "networking_hub" {
  source = "../layers/networking"

  environment          = local.env
  vpc_mode             = "hub"
  vpc_cidr             = var.hub_vpc_cidr
  availability_zones   = var.availability_zones
  nat_subnet_cidrs     = var.hub_nat_subnet_cidrs
  private_subnet_cidrs = var.hub_private_subnet_cidrs
  inspection_subnet_cidrs = var.hub_inspection_subnet_cidrs
  enable_flow_logs          = true
  flow_logs_retention_days  = var.flow_logs_retention_days
  create_transit_gateway    = true
  enable_centralized_inspection = var.enable_centralized_inspection
  inspection_eni_id         = var.inspection_eni_id
  tags = local.default_tags
}

# Networking — spoke VPC
module "networking_spoke" {
  source = "../layers/networking"

  environment          = local.env
  vpc_mode             = "spoke"
  vpc_cidr             = var.spoke_vpc_cidr
  availability_zones   = var.availability_zones
  private_subnet_cidrs = var.spoke_private_subnet_cidrs
  enable_flow_logs          = true
  flow_logs_retention_days  = var.flow_logs_retention_days
  transit_gateway_id        = module.networking_hub.transit_gateway_id
  tags = local.default_tags
}

# Identity — IAM, permission boundaries, Access Analyzer
module "identity" {
  source = "../layers/identity"

  environment     = local.env
  account_id      = module.foundation.current_account_id
  org_id          = module.foundation.org_id
  allowed_regions = var.allowed_regions
  tags            = local.default_tags
}

# Security — KMS, GuardDuty, Security Hub, Config
module "security" {
  source = "../layers/security"

  environment                = local.env
  account_id                 = module.foundation.current_account_id
  region                     = var.region
  kms_deletion_window         = var.kms_deletion_window
  security_hub_enable_default_standards = true
  config_delivery_bucket     = var.config_delivery_bucket
  access_analyzer_name       = module.identity.access_analyzer_name
  tags                       = local.default_tags
}

# Observability — cross-account logging, alarms, dashboard
module "observability" {
  source = "../layers/observability"

  environment        = local.env
  region             = var.region
  log_retention_days = var.log_retention_days
  kms_key_arn        = module.security.kms_key_arn
  alarm_email        = var.alarm_email
  cross_account_destination_arn = var.cross_account_destination_arn
  transit_gateway_id = module.networking_hub.transit_gateway_id
  tags               = local.default_tags
}

# Governance — budgets, tag policies
module "governance" {
  source = "../layers/governance"

  environment          = local.env
  owner_team           = var.owner_team
  cost_center          = var.cost_center
  monthly_budget_limit = var.monthly_budget_limit
  budget_alert_email   = var.budget_alert_email
  allowed_regions      = var.allowed_regions
  tags                 = local.default_tags
}
