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
