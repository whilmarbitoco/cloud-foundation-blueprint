output "org_id" {
  description = "AWS Organization ID"
  value       = data.aws_organizations_organization.this.id
}

output "org_master_account_id" {
  description = "AWS Organization master account ID"
  value       = data.aws_organizations_organization.this.master_account_id
}

output "current_account_id" {
  description = "Current AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}
