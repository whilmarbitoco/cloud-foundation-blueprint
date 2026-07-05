# Foundation Architecture

```mermaid
graph TB
  subgraph "AWS Organization"
    subgraph "Management Account"
      ORG["AWS Organizations"]
      SCP["Service Control Policies"]
    end

    subgraph "Security Account"
      GD["GuardDuty"]
      SH["Security Hub"]
      AA["IAM Access Analyzer"]
      CONFIG["AWS Config"]
    end

    subgraph "Log Archive Account"
      CWL["CloudWatch Logs<br/>Cross-Account"]
    end

    subgraph "Shared Services Account (Hub)"
      subgraph "Hub VPC"
        TGW["Transit Gateway"]
        NAT["NAT Gateways"]
        IGW["Internet Gateway"]
        INSP["Inspection Subnets"]
        HPRIV["Private Subnets"]
      end
      KMS["KMS CMK"]
      OBS["Observability<br/>Log Groups + Alarms"]
      GOV["Governance<br/>Budgets + Tag Policy"]
    end

    subgraph "Workload Account (Spoke)"
      subgraph "Spoke VPC"
        SPRIV["Private Subnets"]
        TGW_ATT["TGW Attachment"]
      end
      IDENTITY["IAM Roles<br/>Permission Boundaries"]
    end
  end

  ORG --> SCP
  SCP -->|"Bound regions & actions"| SHARED
  SCP -->|"Bound regions & actions"| WORKLOAD

  SHARED --> TGW
  WORKLOAD --> TGW_ATT
  TGW_ATT --> TGW

  IGW --> NAT
  NAT -->|"Egress via TGW"| INSP
  INSP -->|"Inspection completed"| HPRIV
  TGW -->|"Route to inspection"| INSP

  GD --> SH
  SH --> CONFIG

  CWL -.->|"Log subscription"| OBS
  KMS -.->|"Encrypt logs"| CWL

  IDENTITY -.->|"Assume role"| SHARED

  classDef account fill:#e8f4f8,stroke:#333,stroke-width:1px
  classDef hub fill:#f0f8e8,stroke:#333,stroke-width:1px
  classDef spoke fill:#fef9e7,stroke:#333,stroke-width:1px
  classDef service fill:#f5f5f5,stroke:#666,stroke-width:1px

  class MANAGEMENT,SECURITY,LOG_ARCHIVE account
  class HUB hub
  class WORKLOAD spoke
  class TGW,NAT,IGW,INSP,HPRIV,SPRIV,TGW_ATT service
```

## Hub-Spoke Topology

| Component | Hub VPC | Spoke VPC |
|-----------|---------|-----------|
| Internet Gateway | Yes | No |
| NAT Gateway | Yes | No |
| Transit Gateway | Yes | Attached |
| Private Subnets | Yes | Yes |
| Inspection Subnets | Yes | No |
| Egress | IGW → NAT → Inspection → Private | TGW → Hub → NAT |
| Flow Logs | Yes | Yes |

## Layering Model

Each layer is an independent Terraform module that can be composed into a landing zone:

1. **Foundation** — Account classification, organization data sources
2. **Networking** — Hub/spoke VPC, Transit Gateway, flow logs
3. **Identity** — Permission boundaries, cross-account roles, Access Analyzer
4. **Security** — KMS CMK, GuardDuty, Security Hub, AWS Config
5. **Observability** — Centralized logging, metric filters, alarm taxonomy
6. **Governance** — Budget alerts, tag policies, SCP patterns
