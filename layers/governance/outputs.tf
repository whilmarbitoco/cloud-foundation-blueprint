output "mandatory_tags" {
  description = "Map of mandatory tag keys and default values"
  value       = local.mandatory_tags
}

output "require_tags_policy_arn" {
  description = "ARN of the tag enforcement IAM policy"
  value       = aws_iam_policy.require_tags.arn
}

output "budget_name" {
  description = "Monthly budget name"
  value       = aws_budgets_budget.monthly.budget_name
}
