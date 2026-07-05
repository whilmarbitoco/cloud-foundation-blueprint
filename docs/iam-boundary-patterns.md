# IAM Boundary Patterns

## Permission Boundary

The identity layer creates a permission boundary policy that restricts:

- **Approved actions** — EC2 describe/run/stop/terminate, S3 get/put/list, KMS decrypt/encrypt, CloudWatch metrics, SSM parameters
- **Region restriction** — Conditions on `aws:RequestedRegion` to limit to approved regions
- **Denied actions** — IAM user creation, access key management, organization leave

Attach this boundary to all workload IAM roles.

## Cross-Account Access

A cross-account audit role is provisioned with:
- MFA enforcement via `aws:MultiFactorAuthPresent`
- ReadOnlyAccess + audit-specific permissions (Config, GuardDuty, Security Hub, CloudTrail read)
- Trust from the organization root or specific account

## Break-Glass Support Role

An emergency access role with AdministratorAccess, gated by:
- MFA requirement
- Permission boundary attachment
- Trust from the account root only

## Least-Privilege Principles

1. Start with the permission boundary and add only required actions
2. Use `aws:RequestedRegion` to scope all resource operations
3. Never create IAM users — use roles with federated access
4. Enable IAM Access Analyzer to detect unintended external access
5. Regularly review unused roles and policies via Access Advisor
