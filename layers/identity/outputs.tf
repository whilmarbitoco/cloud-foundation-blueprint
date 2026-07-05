output "permission_boundary_arn" {
  description = "ARN of the permission boundary policy"
  value       = aws_iam_policy.permission_boundary.arn
}

output "cross_account_role_arn" {
  description = "ARN of the cross-account audit role"
  value       = aws_iam_role.cross_account.arn
}

output "support_role_arn" {
  description = "ARN of the break-glass support role"
  value       = aws_iam_role.support.arn
}

output "access_analyzer_name" {
  description = "IAM Access Analyzer name"
  value       = aws_accessanalyzer_analyzer.this.analyzer_name
}
