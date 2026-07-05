output "hub_vpc_id" {
  description = "Hub VPC ID"
  value       = module.networking_hub.vpc_id
}

output "spoke_vpc_id" {
  description = "Spoke VPC ID"
  value       = module.networking_spoke.vpc_id
}

output "transit_gateway_id" {
  description = "Transit Gateway ID"
  value       = module.networking_hub.transit_gateway_id
}

output "kms_key_arn" {
  description = "KMS key ARN"
  value       = module.security.kms_key_arn
}

output "guardduty_detector_id" {
  description = "GuardDuty detector ID"
  value       = module.security.guardduty_detector_id
}

output "cross_account_role_arn" {
  description = "Cross-account audit role ARN"
  value       = module.identity.cross_account_role_arn
}

output "permission_boundary_arn" {
  description = "Permission boundary policy ARN"
  value       = module.identity.permission_boundary_arn
}

output "alarm_topic_arn" {
  description = "SNS topic ARN for alarms"
  value       = module.observability.alarm_topic_arn
}

output "mandatory_tags" {
  description = "Mandatory tags map"
  value       = module.governance.mandatory_tags
}
