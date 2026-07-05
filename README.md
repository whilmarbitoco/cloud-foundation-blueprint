# Cloud Foundation Blueprint

## Business Problem

Growing AWS organizations face fragmentation in how accounts are structured, networked, secured, and governed. Without a standardized foundation:

- **Network sprawl** — ad-hoc VPCs with overlapping CIDRs, no central egress, no inspection path
- **Security gaps** — GuardDuty and Security Hub enabled inconsistently, missing Config rules, no KMS key standard
- **Identity drift** — IAM roles created without permission boundaries, cross-account access uncontrolled
- **Observability silos** — logs scattered across accounts, no consistent alarm taxonomy, no centralized dashboard
- **Cost blind spots** — no budget alerts, missing cost allocation tags, unenforced tagging policy

This blueprint codifies a **cloud foundation / landing zone** — the shared infrastructure that every workload account depends on. It produces a repeatable, opinionated AWS baseline that enforces security, networking, identity, observability, and governance standards from day one.

## Architecture

```mermaid
graph TB
  subgraph "AWS Organization"
    subgraph "Shared Services (Hub)"
      HUB_VPC["Hub VPC<br/>10.0.0.0/16"]
      TGW["Transit Gateway"]
      NAT["NAT Gateway"]
      IGW["Internet Gateway"]
      INSP["Inspection Subnets"]
      KMS["KMS CMK"]
      GD["GuardDuty"]
      SH["Security Hub"]
      CFG["AWS Config"]
      CWL["CloudWatch Logs"]
      DASH["Foundation Dashboard"]
    end

    subgraph "Workload (Spoke)"
      SPOKE_VPC["Spoke VPC<br/>10.1.0.0/16"]
      PRIV["Private Subnets"]
      ATTACH["TGW Attachment"]
      IAM["IAM Roles<br/>Permission Boundaries"]
    end

    subgraph "Organization Layer"
      ORG["AWS Organizations"]
      SCP["Service Control Policies"]
      BUDGET["Budget Alerts"]
      TAGS["Tag Enforcement"]
    end
  end

  SPOKE_VPC -->|"TGW Attach"| TGW
  TGW -->|"Route"| INSP
  IGW --> NAT
  NAT -->|"Egress"| INSP
  INSP -->|"Cleaned"| HUB_VPC

  KMS -.->|"Encrypt"| CWL
  GD --> SH
  SH --> CFG

  ORG -->|"SCP"| HUB_VPC
  ORG -->|"SCP"| SPOKE_VPC
  TAGS -->|"Deny untagged"| IAM

  classDef hub fill:#e8f4f8
  classDef spoke fill:#fef9e7
  classDef org fill:#f0f8e8

  class HUB_VPC,TGW,NAT,IGW,INSP,KMS,GD,SH,CFG,CWL,DASH hub
  class SPOKE_VPC,PRIV,ATTACH,IAM spoke
  class ORG,SCP,BUDGET,TAGS org
```

## Layering Model

| Layer | Module | Resources |
|-------|--------|-----------|
| Foundation | `foundation/` | Organization data sources, account classification |
| Networking | `layers/networking/` | Hub/spoke VPC, Transit Gateway, NAT, flow logs, inspection |
| Identity | `layers/identity/` | Permission boundaries, cross-account roles, Access Analyzer |
| Security | `layers/security/` | KMS CMK, GuardDuty, Security Hub, Config rules |
| Observability | `layers/observability/` | Cross-account logging, metric filters, alarm taxonomy, dashboard |
| Governance | `layers/governance/` | Budget alerts, tag enforcement policy, SCP patterns |

Each layer is a self-contained Terraform module with clear interfaces. Compose only what you need.

## Usage

### 1. Bootstrap State Backend

```bash
aws configure
cd bootstrap
terraform init
terraform apply
```

Or use the [AWS CLI script](scripts/setup-backend.sh):
```bash
bash bootstrap/setup-backend.sh
```

### 2. Deploy the Foundation

```bash
cp examples/terraform.tfvars.example examples/terraform.tfvars
# Edit examples/terraform.tfvars with your values

make init
make plan
make apply
```

### 3. Composition Principles

- Start with the **hub VPC** in a shared services account
- Attach **spoke VPCs** from workload accounts via Transit Gateway
- All workload subnets are **private only** — egress through hub NAT + inspection
- Apply the **permission boundary** to all workload IAM roles
- Enable **AWS Config** with the provided rules skeleton
- Route all logs to a **centralized log archive** account
- Enforce **mandatory tags** via the governance layer

## Cost Overview

| Component | Estimated Monthly Cost |
|-----------|----------------------|
| Hub VPC + NAT Gateways (2 AZ) | ~$35 |
| Transit Gateway | ~$36 |
| KMS Key | ~$1 |
| GuardDuty | ~$5 |
| Security Hub | ~$15 |
| AWS Config | ~$5 |
| CloudWatch Logs | ~$5 |
| **Foundation Total** | **~$102/mo** |

> Prices are estimates for us-east-1. Actual costs vary by data transfer, log volume, and number of Config rules.

## Tagging Guardrails

The governance layer enforces:
- **Mandatory tags:** Environment, CostCenter, Owner, ManagedBy, CreatedBy
- **Deny creation** of resources missing mandatory tags
- **Monthly budget alerts** at 80% forecasted and 100% actual
- **Cost allocation** via tag-based cost filters

## Repository Structure

```
terraform-env-factory/
├── foundation/              # Account context, org data
├── layers/                  # Composable foundation layers
│   ├── networking/          # Hub-spoke VPC, TGW, NAT, inspection
│   ├── identity/            # Permission boundaries, IAM roles
│   ├── security/            # KMS, GuardDuty, Security Hub, Config
│   ├── observability/       # Cross-account logging, alarms, dashboard
│   └── governance/          # Budgets, tag policies, SCP patterns
├── bootstrap/               # Remote state backend (S3 + DynamoDB)
├── docs/                    # Architecture, tagging, IAM boundary docs
├── examples/                # Complete landing zone composition
├── versions.tf              # Required providers and versions
├── Makefile                 # Wrapper targets
└── README.md
```
