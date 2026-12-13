# CloudBridge Architecture

> Status: Initial skeleton (Phase 2). Detailed network, compute, database, Kubernetes, Atlantis, and DNS diagrams will be added as each phase is implemented and verified.

## Planned Multi-Cloud Workflow

```text
Developer → GitHub Pull Request → Atlantis → Terraform Plan → Security Scanning → Human Approval → Terraform Apply → Cloud Infrastructure
```

## Planned Cloud Components

- **AWS (`ap-south-1`)**: Independent VPC (`10.0.0.0/16`), public/private subnets, ECR, EKS, RDS/databases, S3 remote state backend.
- **Azure (`centralindia`)**: Independent VNet (`10.10.0.0/16`), public/private subnets, ACR, AKS, Azure SQL/PostgreSQL, Azure Blob remote state backend.
- **Shared DNS (`shared/dns`)**: Cloudflare DNS routing (to be configured when domain and API token are supplied).

---

## AWS Networking Architecture (Phase 3 — Planned / Validated)

Implemented via reusable module [modules/aws-vpc](file:///home/kalu/Coding/cloudsbridge/modules/aws-vpc/main.tf) and invoked by root stack [aws/networking](file:///home/kalu/Coding/cloudsbridge/aws/networking/main.tf).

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
