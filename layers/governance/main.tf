locals {
  name_prefix = "${var.environment}-governance"

  # Tag compliance rules expressed as locals for reuse
  mandatory_tags = merge(var.additional_mandatory_tags, {
    Environment = var.environment
    ManagedBy   = "terraform"
    Owner       = var.owner_team
    CostCenter  = var.cost_center
    CreatedBy   = "terraform-env-factory"
    Terraform   = "true"
  })

  prohibited_tag_values = {
    Environment = ["", "null"]
    CostCenter  = ["", "unknown", "not-assigned"]
  }
}

# Cost allocation tags
resource "aws_ec2_tag" "cost_allocation" {
  for_each = local.mandatory_tags

  resource_id = data.aws_caller_identity.current.account_id
  key         = each.key
  value       = each.value
}

data "aws_caller_identity" "current" {}

# Budget alert
resource "aws_budgets_budget" "monthly" {
  name         = "${local.name_prefix}-monthly-budget"
  budget_type  = "COST"
  limit_amount = var.monthly_budget_limit
  limit_unit   = "USD"
  time_period_start = "2025-01-01_00:00"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator       = "GREATER_THAN"
    threshold                 = 80
    threshold_type            = "PERCENTAGE"
    notification_type         = "FORECASTED"
    subscriber_email_addresses = [var.budget_alert_email]
  }

  notification {
    comparison_operator       = "GREATER_THAN"
    threshold                 = 100
    threshold_type            = "PERCENTAGE"
    notification_type         = "ACTUAL"
    subscriber_email_addresses = [var.budget_alert_email]
  }

  cost_filters = {
    TagKeyValue = "CostCenter$${var.cost_center}"
  }

  tags = merge(var.tags, {
    Environment = var.environment
  })
}

# Resource policy — require tags on all resources in the account
resource "aws_iam_policy" "require_tags" {
  name        = "${local.name_prefix}-require-tags"
  description = "Deny creation of resources missing mandatory tags"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DenyMissingMandatoryTags"
        Effect = "Deny"
        Action = [
          "ec2:CreateVpc",
          "ec2:CreateSubnet",
          "ec2:CreateSecurityGroup",
          "ec2:CreateInternetGateway",
          "ec2:CreateNatGateway",
          "ec2:CreateVpnGateway",
          "ec2:CreateCustomerGateway",
          "ec2:CreateVpnConnection",
          "ec2:CreateNetworkInterface",
          "ec2:CreateVolume",
          "ec2:CreateTags"
        ]
        Resource = "*"
        Condition = {
          Null = {
            "aws:RequestTag/Environment" = "true",
            "aws:RequestTag/CostCenter"  = "true",
            "aws:RequestTag/Owner"       = "true"
          }
        }
      },
      {
        Sid    = "DenyProhibitedTagValues"
        Effect = "Deny"
        Action = [
          "ec2:CreateTags",
          "ec2:DeleteTags"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:RequestTag/CostCenter" = ["", "unknown", "not-assigned"]
          }
        }
      }
    ]
  })

  tags = merge(var.tags, {
    Environment = var.environment
  })
}

# SCP hints (commented reference patterns for AWS Organizations)
# Apply at the organization root OU via aws_organizations_policy:
#
# resource "aws_organizations_policy" "deny_leaving_org" {
#   name = "DenyLeaveOrganization"
#   type = "SERVICE_CONTROL_POLICY"
#   content = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Effect = "Deny"
#         Action = "organizations:LeaveOrganization"
#         Resource = "*"
#       }
#     ]
#   })
# }
#
# resource "aws_organizations_policy" "deny_unapproved_regions" {
#   name = "DenyUnapprovedRegions"
#   type = "SERVICE_CONTROL_POLICY"
#   content = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Effect = "Deny"
#         Action = "*"
#         Resource = "*"
#         Condition = {
#           StringNotEquals = {
#             "aws:RequestedRegion" = var.allowed_regions
#           }
#         }
#       }
#     ]
#   })
# }
# 
# resource "aws_organizations_policy" "deny_root_user" {
#   name = "DenyRootUserActions"
#   type = "SERVICE_CONTROL_POLICY"
#   content = jsonencode({
#     Version = "2012-10-17"
#     Statement = [
#       {
#         Effect = "Deny"
#         Action = "*"
#         Resource = "*"
#         Condition = {
#           StringLike = {
#             "aws:PrincipalArn" = ["arn:aws:iam::*:root"]
#           }
#         }
#       }
#     ]
#   })
# }
