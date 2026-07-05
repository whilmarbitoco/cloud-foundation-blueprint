# Tagging Strategy

## Mandatory Tags

Every resource created by this foundation must carry these tags:

| Tag | Description | Example |
|-----|-------------|---------|
| `Environment` | Deployment environment | `dev`, `staging`, `prod` |
| `ManagedBy` | Tool that manages the resource | `terraform` |
| `Owner` | Team responsible | `platform`, `data-engineering` |
| `CostCenter` | Cost allocation code | `platform-engineering` |
| `CreatedBy` | Source blueprint | `terraform-env-factory` |
| `Terraform` | Terraform-managed flag | `true` |

## Namespace Conventions

- Resources: `{environment}-{layer}-{name}` — e.g. `prod-net-vpc`, `dev-sec-kms-key`
- IAM roles: `{environment}-{layer}-{role-name}`
- Log groups: `/aws/{environment}/{component}`
- KMS aliases: `alias/{environment}/{purpose}`

## Cost Tag Enforcement

The governance layer deploys an IAM policy that denies creation of resources missing the `Environment`, `CostCenter`, or `Owner` tags. Attach this policy as a permissions boundary to all workload roles.
