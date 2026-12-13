# CloudBridge — Multi-Cloud Infrastructure as Code

CloudBridge is a multi-cloud Infrastructure as Code (IaC) and application delivery platform spanning **AWS** and **Microsoft Azure**, built with **Terraform**, **Docker**, **Kubernetes**, **Atlantis**, **Cloudflare**, **TFLint**, **Checkov**, **Trivy**, and **Infracost**.

## Target Workflow

```text
Developer → GitHub Pull Request → Atlantis → Terraform Plan → Security Scanning → Human Approval → Terraform Apply → Cloud Infrastructure
```

## Project Status

Completed **Phase 1 (Environment Verification)**, **Phase 2 (Terraform Provider Configuration)**, and **Phase 3 (AWS Networking — Planned & Validated, Not Applied)**.
See [docs/environment-report.md](docs/environment-report.md) and [docs/implementation-report.md](docs/implementation-report.md) for verified status, tool versions, and milestone evidence.

## Repository Structure

```text
cloudsbridge/
├── aws/
│   ├── networking/          # Independent AWS VPC/networking Terraform stack
│   ├── compute/             # AWS compute resources (upcoming)
│   ├── databases/           # AWS database resources (upcoming)
│   └── containers/          # AWS ECR / EKS resources (upcoming)
├── azure/
│   ├── networking/          # Independent Azure VNet/networking Terraform stack
│   ├── compute/             # Azure compute resources (upcoming)
│   ├── databases/           # Azure database resources (upcoming)
│   └── containers/          # Azure ACR / AKS resources (upcoming)
├── modules/
│   ├── aws-vpc/             # Reusable AWS VPC module (upcoming)
│   └── azure-vnet/          # Reusable Azure VNet module (upcoming)
├── shared/
│   └── dns/                 # Cloudflare DNS configuration (upcoming)
├── app/                     # Containerized Flask application (upcoming)
├── k8s/                     # Kubernetes manifests (upcoming)
├── atlantis/                # Atlantis server documentation and local setup
├── scripts/                 # Helper and validation scripts
└── docs/                    # Architecture, setup, troubleshooting, and reports
```

## Prerequisites

- **Git** (`>= 2.x`)
- **Terraform** (`>= 1.10`)
- **AWS CLI** authenticated (`aws sts get-caller-identity`)
- **Azure CLI** authenticated (`az login` and `az account show`)
- **Docker** (running daemon)
- **kubectl** and **minikube** (or `kind`) for local Kubernetes validation
- **curl** and **jq**
- Optional/Upcoming CI & Security tools: `tflint`, `checkov`, `trivy`, `infracost`

## Quick Start (Current Phase)

### 1. Clone and Verify Authentication

```bash
git clone <your-repo-url> cloudsbridge
cd cloudsbridge

# Verify AWS CLI authentication (uses AWS CLI credential chain, region ap-south-1)
aws sts get-caller-identity
aws configure get region

# Verify Azure CLI authentication
az account show --output table
```

### 2. Validate & Plan AWS Networking Stack

The AWS networking stack (`aws/networking`) consumes the reusable VPC module (`modules/aws-vpc`) to define:
- VPC `10.0.0.0/16` in `ap-south-1` (`ap-south-1a` configurable via `var.availability_zone`)
- Public subnet `10.0.1.0/24` with Internet Gateway route (`0.0.0.0/0`)
- Private subnet `10.0.2.0/24` with local-only route table (no NAT Gateway)
- Restricted default, public-tier, and private-tier security groups (no `0.0.0.0/0` SSH or DB access)

```bash
cd aws/networking
terraform fmt -check -recursive
terraform init -input=false
terraform validate
terraform plan -input=false
```

> **Note:** Do not run `terraform apply` without explicit review and approval.

### 3. Validate Azure Networking Terraform Stack

Export the active Azure subscription ID dynamically (do not hardcode it):

```bash
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
cd azure/networking
terraform fmt -check
terraform init
terraform validate
```

## Security Practices

- Never commit `.tfstate`, `.tfvars`, `.env`, keys, or credential files.
- Never hardcode AWS keys, Azure subscription IDs, or API tokens in Terraform files.
- Do not run `terraform apply` or `terraform destroy` without review and explicit approval.

## Documentation

- [Environment Report](docs/environment-report.md)
- [Implementation Report](docs/implementation-report.md)
- [Atlantis Guide](atlantis/README.md) (placeholder until Phase 9)
