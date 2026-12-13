# CloudBridge Architecture

> Status: AWS and Azure networking are implemented and validated by Terraform plan, but neither has been deployed. Compute, databases, Kubernetes, Atlantis, CI/CD, and DNS remain planned.

## Planned Multi-Cloud Workflow

```text
Developer → GitHub Pull Request → Atlantis → Terraform Plan → Security Scanning → Human Approval → Terraform Apply → Cloud Infrastructure
```

## Planned Cloud Components

- **AWS (`ap-south-1`)**: Independent VPC (`10.0.0.0/16`), public/private subnets, ECR, EKS, RDS/databases, S3 remote state backend.
- **Azure (`centralindia`)**: Independent VNet (`10.10.0.0/16`), public/private subnets, ACR, AKS, Azure SQL/PostgreSQL, Azure Blob remote state backend.
- **Shared DNS (`shared/dns`)**: Cloudflare DNS routing (to be configured when domain and API token are supplied).

---

## AWS Networking Architecture (Phase 3 — Implemented / Validated / Not Deployed)

Implemented via reusable module [modules/aws-vpc](../modules/aws-vpc/main.tf) and invoked by root stack [aws/networking](../aws/networking/main.tf).

```text
AWS Region: ap-south-1 (AZ: ap-south-1a, configurable via var.availability_zone)
VPC: 10.0.0.0/16 (DNS support + DNS hostnames enabled)
├── Public Subnet: 10.0.1.0/24 (map_public_ip_on_launch = false)
│   ├── Route Table (public-rt): 0.0.0.0/0 → Internet Gateway (igw)
│   └── Security Group (public_app):
│       ├── Ingress: Configurable via var.public_ingress_rules (default: none; SSH/DB 0.0.0.0/0 blocked)
│       └── Egress: TCP 8080 → private SG; TCP 443 → 0.0.0.0/0 (configurable)
└── Private Subnet: 10.0.2.0/24 (map_public_ip_on_launch = false)
    ├── Route Table (private-rt): Local VPC route only (no IGW, no NAT Gateway)
    └── Security Group (private):
        ├── Ingress: TCP 8080 ← public_app SG (plus configurable private_ingress_rules)
        └── Egress: TCP 443 → 10.0.0.0/16 (plus configurable private_egress_rules)
Default VPC Security Group: Locked down via aws_default_security_group (no ingress/egress rules)
```

### Key Design Decisions

- **No NAT Gateway initially:** Avoids recurring hourly and per-GB NAT Gateway charges during early phases.
- **Parameterized Availability Zone:** Avoids `data "aws_availability_zones"` because the active AWS Organization SCP (`p-cofsgflu`) explicitly denies `ec2:DescribeAvailabilityZones`.
- **Standalone SG rules & routes:** Uses `aws_route` and `aws_vpc_security_group_{ingress,egress}_rule` resources for clean modularity and Terraform state diffs.

## Azure Networking Architecture (Phase 4 — Implemented / Validated / Not Deployed)

Implemented by [modules/azure-vnet](../modules/azure-vnet/main.tf) and invoked by [azure/networking](../azure/networking/main.tf).

```text
Azure Region: centralindia
Resource Group: cloudbridge-dev-net-rg
VNet: 10.10.0.0/16
├── Public subnet: 10.10.1.0/24 + public NSG
│   ├── Inbound Internet denied unless a higher priority custom ingress rule allows it
│   └── Outbound HTTPS to Internet explicitly allowed
└── Private subnet: 10.10.2.0/24 + private NSG
    ├── TCP 8080 inbound from public subnet
    └── Default outbound access disabled; Internet egress denied
```

The Azure plan is 15 additions, 0 changes, and 0 destroys. There is no NAT Gateway, public IP, VM, or managed Kubernetes resource. Review NSG platform default rules before deployment: the private NSG does not explicitly deny all Virtual Network inbound traffic, and the public NSG does not explicitly deny general Internet egress (Azure default NSG rules remain applicable).

## Phase 5 State Architecture (Prepared / Not Provisioned)

```text
AWS networking dev  ── S3 dev bucket  ── networking/terraform.tfstate + .tflock
AWS networking prod ── S3 prod bucket ── networking/terraform.tfstate + .tflock

Azure networking dev  ── Blob dev account/container ── networking-dev.tfstate (Blob lease lock)
Azure networking prod ── Blob prod account/container ── networking-prod.tfstate (Blob lease lock)
```

Each cloud and environment has a separate state storage boundary. S3 uses bucket versioning, SSE-S3 default encryption, Block Public Access, Bucket Owner Enforced ownership, a TLS-only bucket policy, and Terraform's native S3 lockfile. Azure uses a separate StorageV2 account per environment, private container, platform encryption, HTTPS/TLS 1.2, disabled Shared Key and anonymous Blob access, storage firewall allowlisting, Blob versioning, and 30-day Blob/container soft-delete retention. Terraform's Azure backend uses Microsoft Entra ID via Azure CLI locally and Blob lease locking. Neither Terraform root currently declares a backend; template blocks must be deliberately copied into a root only during an approved migration. Bootstrap and migration are **NOT EXECUTED**.

The S3 lockfile requires `use_lockfile = true` (Terraform 1.10+); Azure Blob state supports native locking and consistency checks. See the [S3 backend documentation](https://developer.hashicorp.com/terraform/language/backend/s3) and [AzureRM backend documentation](https://developer.hashicorp.com/terraform/language/backend/azurerm).
