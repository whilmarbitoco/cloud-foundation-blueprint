locals {
  name_prefix = "${var.environment}-observability"
}

# Cross-account log group — centralized
resource "aws_cloudwatch_log_group" "centralized" {
  name              = "/aws/${var.environment}/centralized"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn

  tags = merge(var.tags, {
    Environment = var.environment
  })
}

# Infrastructure log group
resource "aws_cloudwatch_log_group" "infrastructure" {
  name              = "/aws/${var.environment}/infrastructure"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn

  tags = merge(var.tags, {
    Environment = var.environment
  })
}

# VPC flow logs subscription filter — cross-account destination
resource "aws_cloudwatch_log_subscription_filter" "centralized" {
  count = var.cross_account_destination_arn != null ? 1 : 0

  name            = "${local.name_prefix}-subscription"
  log_group_name  = aws_cloudwatch_log_group.centralized.name
  filter_pattern  = ""
  destination_arn = var.cross_account_destination_arn
}

# Metrics namespace
resource "aws_cloudwatch_log_metric_filter" "error_count" {
  name           = "${local.name_prefix}-error-count"
  pattern        = "ERROR"
  log_group_name = aws_cloudwatch_log_group.infrastructure.name

  metric_transformation {
    name          = "${var.environment}ErrorCount"
    namespace     = var.metrics_namespace
    value         = "1"
    default_value = "0"
  }
}

resource "aws_cloudwatch_log_metric_filter" "warn_count" {
  name           = "${local.name_prefix}-warn-count"
  pattern        = "WARN"
  log_group_name = aws_cloudwatch_log_group.infrastructure.name

  metric_transformation {
    name          = "${var.environment}WarnCount"
    namespace     = var.metrics_namespace
    value         = "1"
    default_value = "0"
  }
}

# SNS topic for alarm notifications
resource "aws_sns_topic" "alarms" {
  name              = "${local.name_prefix}-alarms"
  kms_master_key_id = var.kms_key_arn

  tags = merge(var.tags, {
    Environment = var.environment
  })
}

resource "aws_sns_topic_subscription" "alarms_email" {
  count     = var.alarm_email != "" ? 1 : 0
  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

# Alarm taxonomy — infrastructure health
resource "aws_cloudwatch_metric_alarm" "flow_logs_delivery" {
  alarm_name          = "${var.environment}-flow-logs-delivery-failed"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "DeliveryFailedCount"
  namespace           = "AWS/FlowLogs"
  period              = 300
  statistic           = "Sum"
  threshold           = 0
  treat_missing_data  = "notBreaching"

  alarm_description = "VPC flow log delivery failures detected"
  alarm_actions     = [aws_sns_topic.alarms.arn]

  tags = merge(var.tags, {
    Environment = var.environment
  })
}

resource "aws_cloudwatch_metric_alarm" "nat_gateway_ports" {
  alarm_name          = "${var.environment}-nat-gw-port-allocation"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "ActiveConnectionCount"
  namespace           = "AWS/NATGateway"
  period              = 300
  statistic           = "Average"
  threshold           = 1000000
  treat_missing_data  = "notBreaching"

  alarm_description = "NAT Gateway approaching port allocation limit"
  alarm_actions     = [aws_sns_topic.alarms.arn]

  tags = merge(var.tags, {
    Environment = var.environment
  })
}

resource "aws_cloudwatch_metric_alarm" "tgw_attachment_drop" {
  alarm_name          = "${var.environment}-tgw-attachment-drop"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "PacketDropCountBlackHole"
  namespace           = "AWS/TransitGateway"
  period              = 300
  statistic           = "Sum"
  threshold           = 0
  treat_missing_data  = "notBreaching"

  alarm_description = "Transit Gateway attachment dropping packets (black hole)"
  alarm_actions     = [aws_sns_topic.alarms.arn]

  dimensions = {
    TransitGateway = var.transit_gateway_id
  }

  tags = merge(var.tags, {
    Environment = var.environment
  })
}

resource "aws_cloudwatch_metric_alarm" "tgw_attachment_bytes" {
  alarm_name          = "${var.environment}-tgw-attachment-idle"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 10
  metric_name         = "BytesIn"
  namespace           = "AWS/TransitGateway"
  period              = 3600
  statistic           = "Sum"
  threshold           = 1000
  treat_missing_data  = "notBreaching"

  alarm_description = "Transit Gateway attachment has minimal traffic — possible stale attachment"
  alarm_actions     = [aws_sns_topic.alarms.arn]

  dimensions = {
    TransitGateway = var.transit_gateway_id
  }

  tags = merge(var.tags, {
    Environment = var.environment
  })
}

# Dashboard — foundation topology
resource "aws_cloudwatch_dashboard" "this" {
  dashboard_name = "${var.environment}-foundation-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["AWS/NATGateway", "ActiveConnectionCount", { stat = "Sum" }],
            ["AWS/NATGateway", "PacketsOutToSource", { stat = "Sum" }]
          ]
          period = 300
          stat   = "Sum"
          region = var.region
          title  = "${var.environment} NAT Gateway"
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["AWS/TransitGateway", "BytesIn", { stat = "Sum" }],
            ["AWS/TransitGateway", "BytesOut", { stat = "Sum" }]
          ]
          period = 300
          stat   = "Sum"
          region = var.region
          title  = "${var.environment} Transit Gateway"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["AWS/FlowLogs", "DeliverySuccessRate", { stat = "Average" }]
          ]
          period = 300
          stat   = "Average"
          region = var.region
          title  = "${var.environment} VPC Flow Log Delivery"
        }
      }
    ]
  })
}
