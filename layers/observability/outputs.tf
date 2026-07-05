output "centralized_log_group" {
  description = "Centralized CloudWatch log group name"
  value       = aws_cloudwatch_log_group.centralized.name
}

output "centralized_log_group_arn" {
  description = "Centralized CloudWatch log group ARN"
  value       = aws_cloudwatch_log_group.centralized.arn
}

output "infrastructure_log_group" {
  description = "Infrastructure CloudWatch log group name"
  value       = aws_cloudwatch_log_group.infrastructure.name
}

output "alarm_topic_arn" {
  description = "SNS topic ARN for alarms"
  value       = aws_sns_topic.alarms.arn
}

output "dashboard_name" {
  description = "CloudWatch dashboard name"
  value       = aws_cloudwatch_dashboard.this.dashboard_name
}

output "metrics_namespace" {
  description = "Custom metrics namespace"
  value       = var.metrics_namespace
}
