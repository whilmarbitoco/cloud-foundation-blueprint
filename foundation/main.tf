locals {
  account_type = {
    prod  = "production"
    stage = "non-production"
    dev   = "non-production"
    shared = "shared-services"
    sec   = "security"
    logs  = "log-archive"
  }

  org_ou_map = {
    production     = "ou-production"
    non-production = "ou-nonprod"
    shared-services = "ou-shared"
    security       = "ou-security"
    log-archive    = "ou-log-archive"
  }
}

data "aws_organizations_organization" "this" {}

data "aws_caller_identity" "current" {}

output "organization" {
  description = "AWS Organization details"
  value = {
    id             = data.aws_organizations_organization.this.id
    arn            = data.aws_organizations_organization.this.arn
    master_account_id = data.aws_organizations_organization.this.master_account_id
    available_policy_types = data.aws_organizations_organization.this.non_master_accounts
  }
}

output "current_account" {
  description = "Current AWS account details"
  value = {
    account_id = data.aws_caller_identity.current.account_id
    arn        = data.aws_caller_identity.current.arn
  }
}

output "account_classification" {
  description = "Classifies this account based on naming convention"
  value = lookup(local.account_type, var.account_role, "workload")
}
