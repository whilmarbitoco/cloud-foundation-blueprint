output "kms_key_arn" {
  description = "KMS key ARN"
  value       = aws_kms_key.this.arn
}

output "kms_key_alias" {
  description = "KMS key alias ARN"
  value       = aws_kms_alias.this.arn
}

output "guardduty_detector_id" {
  description = "GuardDuty detector ID"
  value       = aws_guardduty_detector.this.id
}

output "security_hub_account_id" {
  description = "Security Hub account ARN"
  value       = aws_securityhub_account.this.id
}

output "config_recorder_name" {
  description = "AWS Config recorder name"
  value       = aws_config_configuration_recorder.this.name
}
