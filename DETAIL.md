# Cloud Foundation Blueprint

Convert `/opt/data/projects/terraform-env-factory` from application-focused env factory into a pure **cloud foundation / landing zone** blueprint.

## Requirements

1. Repo structure for infrastructure-only foundation.
- `foundation/` — base AWS foundation module(s)
- `layers/` — composable layers: networking, identity, security, observability, governance
- `bootstrap/` — remote backend setup (S3 + DynamoDB lock)
- `docs/` — architecture diagrams, tagging strategy, IAM boundary patterns
- `examples/` — minimal root stack to wire layers together
- Root: `versions.tf`, `README.md`

2. Content focus: cloud engineering, not application hosting.
- Landing zone / account structure hints (org-level optional extension points)
- Hub-spoke VPC topology template (hub + spokes)
- Transit Gateway skeleton
- Private subnets only; egress via NAT + centralized inspection
- Identity: IAM policies, role boundaries, least-privilege patterns, permission boundaries
- Security baseline: KMS Customer-managed key foundation, GuardDuty enablement, Security Hub standards, Config rules skeleton, IAM Access Analyzer
- Observability: centralized cross-account CloudWatch logging pattern, metrics namespace, structured alarm taxonomy
- Governance: cost/tagging policy, budget alerts, service control policy / SCP hints, resource policies
- State hygiene: remote backend, locking, env separation

3. Out of scope (hard limit)
- No ALB/ASG/app compute/storage service patterns
- No RDS / secrets-rotation / app secrets
- No bootstrap/CI/CD for applications
- No WAF/Shield beyond mention in governance
- No multi-cloud adapters

4. README order
- Business problem statement
- Architecture diagram (Mermaid) — foundation topology
- Layering model
- Usage / apply/principles
- Cost overview and tagging/budget guardrails

5. Style
- Clean, opinionated HCL
- Clear module interfaces with descriptive names
- Use locals for policy/guardrail constants
