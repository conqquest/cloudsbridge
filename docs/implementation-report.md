# CloudBridge — Project Implementation Report

> Mandatory living engineering record. Updated after every completed milestone with verified commands, outputs, and file changes.

## Current Audit — 2026-12-13

This audit supersedes stale status statements in the historical milestone notes below. Repository reviewed at commit `42de65c`; working tree was clean before this Phase 5 change. Git remote `origin` is configured. No cloud resource has been applied by this audit or Phase 5.

| Area | Actual status and evidence |
|---|---|
| Phase 1: repository foundation | Implemented; Git history contains four commits from initial scaffold through Azure networking. |
| Phase 2: providers | Implemented. AWS provider `6.75.0` and AzureRM `4.81.0`; separate local-backend roots. |
| Phase 3: AWS networking | Implemented and validated. `terraform fmt -check -recursive`, init, and validate passed. Plan: **16 to add, 0 to change, 0 to destroy**. Not deployed. |
| Phase 4: Azure networking | Implemented and validated. `terraform fmt -check -recursive`, init, and validate passed. Plan: **15 to add, 0 to change, 0 to destroy**. Not deployed. |
| Phase 5: remote state | Backend templates, environment configs, and guarded bootstrap scripts are implemented. Remote storage provisioning and state migration are **NOT EXECUTED**. Existing roots remain on local state. |
| Later phases | Not implemented beyond placeholders/Atlantis notes. No app, Kubernetes manifests, CI workflow, Atlantis config, or Cloudflare config is present. |

### Current review findings

- Both stacks commit `.terraform.lock.hcl`; current plans reused the locked providers. Both states are local. No state file is tracked.
- The AWS stack has a public route to an Internet Gateway but no public IP assignment by default; its public security group has no ingress by default. The private subnet has no internet route or NAT. Private security group egress is TCP 443 within the VPC; the public group permits TCP 443 to the Internet and app traffic to the private group.
- Azure creates a Resource Group, VNet, two subnets, two NSGs, explicit rules, and subnet associations. The private subnet disables default outbound access and has an explicit Internet egress deny. Review Azure built-in NSG rules: private inbound still inherits `AllowVNetInBound`; the public NSG has no explicit deny for general Internet egress, so the built-in outbound allow can permit more than the named HTTPS rule suggests.
- The plans include no VM, NAT Gateway, public IP, load balancer, database, or Kubernetes resources. No cloud resources were created. No Terraform state was overwritten.
- Source review found no credential/token/private-key literals in the tracked Terraform configuration or examples. Provider authentication uses the local AWS CLI chain and Azure CLI/environment. Terraform outputs expose account/tenant identifiers when plans are printed; avoid publishing raw plan logs.
- AWS availability zone selection is hard-coded by default to `ap-south-1a`, avoiding the previously documented denied `DescribeAvailabilityZones` call. SCP permissions for eventual apply remain unverified.
- Terraform init initially failed inside the restricted sandbox because registry DNS/network access was blocked. The authorized network retry succeeded. Azure CLI also required write access for its command log; no authentication configuration was changed.

### Initial Phase 5 audit recommendation (addressed by the implementation below)

The initial recommendation was to decide state boundaries, encryption, access controls, recovery/versioning, locking, bootstrap, and migration before provisioning. The decisions and safe templates are recorded in the Phase 5 section below; provisioning and migration remain separate approval steps.

### Phase 5 implementation — configuration and documentation only

- **Status:** Prepared. Both Terraform roots remain unchanged and continue to use the local backend. No storage resources were created; no state was migrated, copied, deleted, or overwritten; no IAM/RBAC permissions were changed; bootstrap scripts were not executed.
- **AWS design:** Separate S3 bucket per environment, default SSE-S3 encryption, versioning, Block Public Access, Bucket Owner Enforced ownership, TLS-only bucket policy, and S3 native lockfile (`use_lockfile = true`). State object and lock permissions are described as environment-scoped IAM requirements; scripts do not create policies or roles.
- **Azure design:** Separate StorageV2 account/resource group per environment, private `tfstate` container, Entra ID/Azure CLI backend authentication, disabled Shared Key and public Blob access, HTTPS/TLS 1.2, storage firewall allowlist, Blob versioning and 30-day Blob/container soft delete. Blob lease locking is native to the backend.
- **Environment separation:** AWS dev/prod use separate buckets; Azure dev/prod use separate accounts/containers. AWS/Azure state is never shared. Backend partial configs are separate for each environment.
- **Files added:** `backends/aws/{backend.tf.example,dev.s3.tfbackend.example,prod.s3.tfbackend.example}`, `backends/azure/{backend.tf.example,dev.azurerm.tfbackend.example,prod.azurerm.tfbackend.example}`, `scripts/bootstrap-aws-state.sh`, and `scripts/bootstrap-azure-state.sh`.
- **Files updated:** `.gitignore`, `README.md`, `docs/architecture.md`, `docs/setup-guide.md`, `docs/troubleshooting.md`, and this report.
- **Validation:** See the final Phase 5 validation results below; cloud provisioning and migration are deliberately excluded.
- **Cost:** No estimate generated. S3 storage, requests, and versions are metered; SSE-S3 avoids a customer-managed KMS key. Azure LRS Blob storage, transactions, and versions are metered. Retained versions/soft-deleted objects can grow over time.
- **Remaining manual steps:** Review current pricing and network/account policy; obtain separately approved storage provisioning and role setup; run one bootstrap script per environment only after approval; verify controls; back up local state; then perform a separately approved migration and no-op plan review.

---

## A. Project Overview

- **Project Name:** CloudBridge
- **Purpose:** Multi-cloud Infrastructure as Code (IaC) and application delivery platform deploying consistent workloads across AWS and Microsoft Azure with GitOps PR automation, security scanning, and cost estimation.
- **Technologies Used:**
  - **Cloud Providers:** AWS (`ap-south-1`), Microsoft Azure (`centralindia`)
  - **IaC & Automation:** Terraform (`v1.16.0`), Atlantis (upcoming), GitHub PRs (upcoming)
  - **Application & Orchestration:** Docker, Python/Flask (upcoming), Kubernetes / Minikube (upcoming)
  - **DNS & Quality/Security/Cost:** Cloudflare, TFLint, Checkov, Trivy, Infracost (upcoming)
- **Target Architecture Workflow:**
  `Developer → GitHub Pull Request → Atlantis → Terraform Plan → Security Scanning → Human Approval → Terraform Apply → Cloud Infrastructure`

---

## B. Environment Setup

- **Operating System:** Arch Linux (`Linux Kalu 7.3.5-arch1-1 x86_64`)
- **Tools Installed & Verified:**
  - `git` `2.56.1`
  - `docker` Client `29.10.1` / Server `29.10.0` (running)
  - `terraform` `v1.16.0`
  - `aws` `aws-cli/1.46.1`
  - `az` `azure-cli 2.90.0`
  - `kubectl` `v1.37.4`
  - `minikube` `v1.38.1`
  - `curl` `8.24.0`
  - `jq` `jq-1.8.2`
  - `python3` `3.14.10`
- **Tools Missing (For Later Phases):** `tflint`, `checkov`, `trivy`, `infracost`, `kind`
- **AWS Authentication Status:** Authenticated (`arn:aws:iam::699281550273:user/cli_arch`, region `ap-south-1`).
- **Azure Authentication Status:** Authenticated (`Azure for Students`, State `Enabled`, `centralindia` verified available).

See [environment-report.md](environment-report.md) for full details.

---

## C. Repository Structure

| Path | Purpose |
|---|---|
| `.gitignore` | Excludes Terraform state, `.terraform/`, local `.tfvars`, credentials, keys, `.env`, and Python cache files |
| `LICENSE` | MIT License for the repository |
| `README.md` | Project overview, prerequisites, quick-start validation instructions, and security rules |
| `aws/networking/provider.tf` | Terraform `>= 1.10.0` and `hashicorp/aws ~> 6.0` provider config (`ap-south-1`, `default_tags`); no active backend block |
| `aws/networking/variables.tf` | Input variables (`aws_region`, `project_name`, `environment`, `availability_zone`, CIDRs, SG rule maps, `tags`) |
| `aws/networking/main.tf` | Root AWS networking stack calling `modules/aws-vpc` plus `aws_caller_identity` / `aws_region` data sources |
| `aws/networking/outputs.tf` | Outputs for account, region, VPC, subnets, AZ, IGW, route tables, and security groups |
| `aws/networking/terraform.tfvars.example` | Safe example variable overrides for AWS networking (with restricted SG rule example) |
| `aws/networking/.terraform.lock.hcl` | Provider dependency lockfile pinning `hashicorp/aws v6.75.0` |
| `modules/aws-vpc/main.tf` | Reusable VPC module (VPC, restricted default SG, subnets, IGW, route tables, associations, tier SGs & rules) |
| `modules/aws-vpc/variables.tf` | Reusable VPC module variables with CIDR and anti-`0.0.0.0/0` SSH/DB ingress validations |
| `modules/aws-vpc/outputs.tf` | Reusable VPC module outputs (VPC, subnets, IGW, route tables, security groups) |
| `azure/networking/provider.tf` | Terraform `>= 1.10.0` and `hashicorp/azurerm ~> 4.0` provider config (`features {}`, `use_cli = true`, dynamic `subscription_id`); no active backend block |
| `azure/networking/variables.tf` | Networking inputs including subscription, location, CIDRs, ports, NSG rules and tags |
| `azure/networking/main.tf` | Phase 4 invocation of the reusable Azure VNet module and client config data source |
| `azure/networking/outputs.tf` | Location, tenant ID, Resource Group, VNet, subnet, and NSG outputs |
| `azure/networking/terraform.tfvars.example` | Safe example variable overrides for Azure networking |
| `azure/networking/.terraform.lock.hcl` | Provider dependency lockfile pinning `hashicorp/azurerm v4.81.0` |
| `backends/aws/` and `backends/azure/` | Opt-in backend block examples and dev/prod partial backend configs; not loaded by current roots |
| `scripts/bootstrap-aws-state.sh`, `scripts/bootstrap-azure-state.sh` | Explicitly gated state storage bootstrap scripts; not executed |
| `aws/{compute,databases,containers}/.gitkeep` | Directory placeholders for upcoming AWS stacks |
| `azure/{compute,databases,containers}/.gitkeep` | Directory placeholders for upcoming Azure stacks |
| `modules/azure-vnet/{main,variables,outputs}.tf` | Reusable Azure networking module |
| `shared/dns/.gitkeep` | Placeholder for Phase 11 Cloudflare DNS Terraform stack |
| `app/src/.gitkeep` | Placeholder for Phase 7 Flask application |
| `k8s/.gitkeep` | Placeholder for Phase 8 Kubernetes manifests |
| `atlantis/README.md` | Placeholder guide for Phase 9 Atlantis setup |
| `scripts/.gitkeep` | Placeholder for operational/validation scripts |
| `docs/architecture.md` | Initial architecture documentation skeleton |
| `docs/setup-guide.md` | Initial setup and validation instructions |
| `docs/troubleshooting.md` | Troubleshooting guide (initial common issues) |
| `docs/environment-report.md` | Verified OS, tool versions, auth status, and missing dependencies |
| `docs/implementation-report.md` | This mandatory implementation and evidence log |

---

## D. Implementation History

### Milestone 1: Phase 1 (Environment Verification) & Phase 2 (Repository Structure + Provider Configurations)

1. **Milestone Name:** Phase 1 & Phase 2 — Environment Verification, Repository Structure, and Terraform Provider Baseline
2. **Date and Time:** 2026-12-13 11:37–11:40 IST (UTC+05:30)
3. **Objective:** Inspect existing workspace, verify installed CLI/runtime dependencies and cloud authentication, scaffold repository directory layout, configure independent AWS and Azure Terraform providers, initialize and validate both projects without creating cloud infrastructure, and establish documentation.
4. **Files Created:**
   - `.gitignore`, `LICENSE`, `README.md`
   - `aws/networking/{provider.tf,variables.tf,main.tf,outputs.tf,terraform.tfvars.example,.terraform.lock.hcl}`
   - `azure/networking/{provider.tf,variables.tf,main.tf,outputs.tf,terraform.tfvars.example,.terraform.lock.hcl}`
   - `atlantis/README.md`, `docs/{architecture.md,setup-guide.md,troubleshooting.md,environment-report.md,implementation-report.md}`
   - `.gitkeep` placeholders in `aws/{compute,databases,containers}`, `azure/{compute,databases,containers}`, `modules/{aws-vpc,azure-vnet}`, `shared/dns`, `app/src`, `k8s`, `scripts`
5. **Files Modified:** None (initial workspace contained only `.git` on branch `main` with no commits).
6. **Technical Implementation Details:**
   - Separated AWS and Azure Terraform configurations into independent root modules (`aws/networking` and `azure/networking`) to ensure isolated state management.
   - Configured `hashicorp/aws` (`~> 6.0`, resolved `6.75.0`) using AWS CLI credential chain, `ap-south-1` region, and `default_tags`.
   - Configured `hashicorp/azurerm` (`~> 4.0`, resolved `4.81.0`) with `features {}`, `use_cli = true`, and `subscription_id` defaulting to `null` so it reads `ARM_SUBSCRIPTION_ID` dynamically without hardcoding.
   - Excluded `.terraform/`, `*.tfstate*`, `*.tfvars`, keys, and secrets in `.gitignore` while retaining `.terraform.lock.hcl` and `*.tfvars.example`.
7. **Commands Executed:**
   - `ls -la /home/kalu/Coding/cloudsbridge` & `git status`
   - Tool version checks (`git`, `docker`, `terraform`, `aws`, `az`, `kubectl`, `minikube`, `curl`, `jq`, `python3`, `tflint`, `checkov`, `trivy`, `infracost`, `kind`)
   - `docker info --format 'ServerVersion={{.ServerVersion}} OS={{.OperatingSystem}}'`
   - `aws sts get-caller-identity --output json` & `aws configure get region`
   - `aws iam list-attached-user-policies --user-name cli_arch`
   - `az account show --output table` & `az account list-locations ...`
   - `terraform fmt -check -recursive`
   - `(cd aws/networking && terraform init -input=false && terraform validate)`
   - `(export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)" && cd azure/networking && terraform init -input=false && terraform validate)`
8. **Command Results:**
   - All core tools verified working; Docker daemon running (`29.10.0`).
   - AWS and Azure CLI authentication verified.
   - `terraform fmt -check -recursive` exited `0` with no formatting diffs.
   - `aws/networking`: installed `hashicorp/aws v6.75.0`, `terraform validate` returned `Success! The configuration is valid.`
   - `azure/networking`: installed `hashicorp/azurerm v4.81.0`, `terraform validate` returned `Success! The configuration is valid.`
9. **Errors Encountered:**
   - Workspace path check initially looked at lowercase `/home/kalu/coding/cloudsbridge` (`No such file or directory`); actual path is `/home/kalu/Coding/cloudsbridge`.
   - `minikube --version` failed (`unknown flag: --version`); `minikube version` succeeded (`v1.38.1`).
   - Missing optional/upcoming CLI tools detected: `tflint`, `checkov`, `trivy`, `infracost`, `kind`.
10. **How Errors Were Resolved:**
    - Located `/home/kalu/Coding/cloudsbridge`.
    - Used `minikube version` subcommand.
    - Recorded missing security/linting/cost tools in [environment-report.md](environment-report.md) for installation prior to Phase 6 / Phase 10.

### Milestone 2: AWS Networking Implementation

1. **Milestone Name:** Phase 3 — AWS Networking Implementation (Reusable VPC Module & Root Stack Plan)
2. **Date and Time:** 2026-12-13 13:44–13:46 IST (UTC+05:30)
3. **Objective:** Build the reusable `modules/aws-vpc` Terraform module and wire it into `aws/networking` with VPC (`10.0.0.0/16`), public (`10.0.1.0/24`) and private (`10.0.2.0/24`) subnets, Internet Gateway, route tables/associations, and restricted security groups without creating NAT Gateways or applying cloud resources.
4. **Files Created:**
   - `modules/aws-vpc/main.tf`
   - `modules/aws-vpc/variables.tf`
   - `modules/aws-vpc/outputs.tf`
5. **Files Modified:**
   - `aws/networking/main.tf` (wired `module "vpc"` to `../../modules/aws-vpc`)
   - `aws/networking/variables.tf` (added `availability_zone`, `vpc_cidr`, `public_subnet_cidr`, `private_subnet_cidr`, `map_public_ip_on_launch`, `app_port`, SG rule maps, and `tags` while preserving Phase 2 variables)
   - `aws/networking/outputs.tf` (added VPC, subnet, AZ, IGW, route table, and security group outputs)
   - `aws/networking/terraform.tfvars.example` (added Phase 3 networking examples)
   - `docs/architecture.md`, `docs/troubleshooting.md`, `README.md`, `docs/implementation-report.md`
   - Removed `modules/aws-vpc/.gitkeep`
6. **Technical Implementation Details:**
   - **Region & Availability Zone:** `ap-south-1`, AZ `ap-south-1a` (configurable via `var.availability_zone`).
   - **CIDR Allocation:** VPC `10.0.0.0/16` (with `enable_dns_support = true` and `enable_dns_hostnames = true`), public subnet `10.0.1.0/24` (`map_public_ip_on_launch = false`), private subnet `10.0.2.0/24` (`map_public_ip_on_launch = false`).
   - **Routing:** `aws_internet_gateway.this` attached to VPC; `aws_route_table.public` has default route `0.0.0.0/0 → IGW` and associates `aws_subnet.public`; `aws_route_table.private` has only the implicit local VPC route (no IGW, no NAT Gateway) and associates `aws_subnet.private`.
   - **Security Groups:**
     - `aws_default_security_group.default` locks down the VPC's default security group with zero ingress/egress rules.
     - `aws_security_group.public_app` allows configurable `public_ingress_rules` (default `{}`; variable validation rejects `0.0.0.0/0` for all protocols `-1`, SSH `22`, RDP `3389`, MySQL `3306`, and PostgreSQL `5432`), outbound `8080/tcp` to `private` SG, and configurable `public_egress_rules` (default `443/tcp` to `0.0.0.0/0`).
     - `aws_security_group.private` allows inbound `8080/tcp` only from `referenced_security_group_id = aws_security_group.public_app.id` (plus configurable `private_ingress_rules` validating against `0.0.0.0/0`) and outbound `443/tcp` within `10.0.0.0/16`.
   - **Tagging:** Provider `default_tags` (`Project`, `Environment`, `ManagedBy`, `Cloud`, `Component`) combined with module `local.common_tags` and per-resource `Name`/`Tier` tags.
7. **Commands Executed:**
   - `aws ec2 describe-availability-zones --region ap-south-1 --filters "Name=state,Values=available" ...`
   - `terraform fmt -recursive`
   - `cd aws/networking && terraform init -input=false && terraform validate && terraform plan -input=false`
8. **Command Results:**
   - `terraform fmt -recursive`: formatted and exited `0`.
   - `terraform init -input=false`: initialized local backend, registered `module.vpc` in `../../modules/aws-vpc`, reused `hashicorp/aws v6.75.0` from `.terraform.lock.hcl`.
   - `terraform validate`: `Success! The configuration is valid.`
   - `terraform plan -input=false`: `Plan: 16 to add, 0 to change, 0 to destroy.` (10 outputs computed/marked `(known after apply)`).
9. **Errors Encountered:**
   - `aws ec2 describe-availability-zones --region ap-south-1` returned `UnauthorizedOperation` due to an explicit deny in AWS Organizations Service Control Policy `arn:aws:organizations::550681502676:policy/o-8bwwtsfxig/service_control_policy/p-cofsgflu`.
10. **How Errors Were Resolved:**
    - Avoided `data "aws_availability_zones"` in Terraform and parameterized `availability_zone` as a configurable variable (`default = "ap-south-1a"`), allowing `terraform plan` to succeed cleanly with exit code `0`. Documented the SCP restriction in [troubleshooting.md](troubleshooting.md) for verification prior to `terraform apply`.
11. **Resources NOT YET Deployed:**
    - None of the 16 planned AWS networking resources have been applied (`terraform apply` intentionally not executed).

---

## E. Terraform Infrastructure

### AWS (`aws/networking`)

- **Resources Configured:** 16 planned resources via `module.vpc` (`../../modules/aws-vpc`): `aws_vpc`, `aws_default_security_group`, `aws_subnet` (public & private), `aws_internet_gateway`, `aws_route_table` (public & private), `aws_route` (`0.0.0.0/0` to IGW), `aws_route_table_association` (public & private), `aws_security_group` (`public_app` & `private`), `aws_vpc_security_group_ingress_rule` (`private_from_public_app`), and `aws_vpc_security_group_egress_rule` (`public_to_private_app`, `public_custom["https_outbound"]`, `private_vpc_internal`), plus `aws_caller_identity` & `aws_region` data sources.
- **CIDR Blocks:** VPC `10.0.0.0/16`, Public Subnet `10.0.1.0/24`, Private Subnet `10.0.2.0/24`.
- **Region / AZ:** `ap-south-1` / `ap-south-1a` (configurable).
- **Provider Configuration:** `hashicorp/aws ~> 6.0` (locked at `v6.75.0`), `default_tags` enabled, AWS CLI credential chain.
- **Backend Configuration:** Local. Opt-in S3 backend examples now exist outside the root; not configured or initialized.
- **Validation Status:** `PASS` (`terraform fmt -recursive`, `terraform init -input=false`, `terraform validate`, `terraform plan -input=false`).
- **Deployment Status:** Planned only (`16 to add, 0 to change, 0 to destroy`); NOT applied.

### Azure (`azure/networking`)

- **Resources Configured:** Resource Group, VNet, public/private subnets, public/private NSGs, NSG rules, and subnet-to-NSG associations (15 planned resources).
- **CIDR Blocks:** VNet `10.10.0.0/16`; subnets `10.10.1.0/24` and `10.10.2.0/24`.
- **Region:** `centralindia`.
- **Provider Configuration:** `hashicorp/azurerm ~> 4.0` (locked at `v4.81.0`), `features {}`, `use_cli = true`, subscription supplied via `ARM_SUBSCRIPTION_ID` / optional variable.
- **Backend Configuration:** Local. Opt-in Azure Blob backend examples now exist outside the root; not configured or initialized.
- **Validation Status:** `PASS` (`terraform fmt -check -recursive`, init, validate, plan).
- **Plan:** `15 to add, 0 to change, 0 to destroy`.
- **Deployment Status:** Not deployed; no resources applied.

---

## F. Testing Results

| Test | Status | Evidence |
|---|---|---|
| AWS authentication | PASS | AWS provider identity and region data sources resolved successfully during plan; identity values intentionally omitted |
| Azure authentication | PASS | Azure CLI subscription context was resolved dynamically and provider plan succeeded; identifiers intentionally omitted |
| Terraform initialization | PASS | `terraform init -input=false` succeeded in `aws/networking` (`hashicorp/aws v6.75.0`) and `azure/networking` (`hashicorp/azurerm v4.81.0`) |
| Terraform validation | PASS | `terraform fmt -check -recursive` exited `0`; `terraform validate` returned `Success! The configuration is valid.` for both stacks |
| AWS plan | PASS | `cd aws/networking && terraform plan -input=false` exited `0`: `Plan: 16 to add, 0 to change, 0 to destroy.` |
| Azure plan | PASS | 15 to add, 0 to change, 0 to destroy; resources not applied |
| Docker build | NOT STARTED | Deferred to Phase 7 (Flask app) |
| Kubernetes deployment | NOT STARTED | Deferred to Phase 8 |
| Atlantis integration | NOT STARTED | Deferred to Phase 9 |
| Security scanning | NOT STARTED | `tflint`, `checkov`, `trivy` not yet installed; deferred to Phase 6 / Phase 10 |

---

## G. Problems and Solutions

| Issue | Root Cause | Resolution |
|---|---|---|
| `/home/kalu/coding/cloudsbridge` not found | Directory name uses capitalized `Coding` (`/home/kalu/Coding/cloudsbridge`) | Located exact directory and used `/home/kalu/Coding/cloudsbridge` |
| `minikube --version` error | `minikube` uses the `version` subcommand rather than `--version` | Ran `minikube version` and confirmed `v1.38.1` |
| `aws ec2 describe-availability-zones` `UnauthorizedOperation` | AWS Organization SCP (`p-cofsgflu`) explicitly denies `ec2:DescribeAvailabilityZones` | Parameterized `availability_zone` via `var.availability_zone` (`ap-south-1a`) instead of `data.aws_availability_zones`; documented SCP verification needed before `apply` |

---

## H. Cost and Security

- **Resources Generating Charges Currently:** None. No cloud resources have been provisioned (`terraform apply` not run).
- **Phase 3 Cost Considerations:** The planned AWS networking stack includes no compute, NAT Gateway, or public IP resources. Data transfer can still incur charges; check current regional pricing before deployment. No cost estimate was generated in this audit.
- **Security Risks Identified:**
  - AWS IAM user `cli_arch` currently has `AdministratorAccess` and `AIDevOpsAgentFullAccess` attached. Documented as a temporary learning risk; must be replaced with least-privilege IAM policies before production/CI automation.
  - AWS Organization SCP (`p-cofsgflu`) restricts at least `ec2:DescribeAvailabilityZones`; verify whether EC2 VPC creation actions are permitted before running `terraform apply`.
  - Azure subscription ID is intentionally not hardcoded in `.tf` or `.tfvars.example` files and was supplied dynamically via `ARM_SUBSCRIPTION_ID` for validation and planning.
- **Phase 5 backend cost considerations:** No estimate generated and no backend provisioned. AWS S3 storage/requests/version retention and Azure LRS storage/transactions/version retention incur usage-based charges. Separate production storage increases the number of maintained resources. Check current regional pricing before provisioning.
- **Cleanup Requirements:** None currently (no cloud resources created; local `.terraform/` cache is gitignored).

---

## I. Pending Tasks

- **Phase 3/4 Deployment:** Not deployed. No apply is authorized by this audit; AWS SCP permissions remain unverified.
- **Phase 5 provisioning and migration:** Backend templates/scripts are prepared, but storage provisioning and state migration are **NOT EXECUTED**. Wait for separate explicit approval.
- **Phase 5:** Design and document remote state backends (AWS S3 native lockfile; Azure Blob lease locking), bootstrap/recovery and migration. Preserve local state until a separately reviewed migration.
- **Phase 6:** Install `tflint` and `checkov`, run validation and security scans across Terraform stacks.
- **Phase 7:** Build and test containerized Flask application (`app/`).
- **Phase 8:** Create Kubernetes manifests (`k8s/`), validate locally with `minikube`, and design ECR/EKS + ACR/AKS stacks (with cost approval before provisioning).
- **Phase 9:** Configure Atlantis (`atlantis.yaml`, `atlantis/README.md`, GitHub webhook integration, local Docker test).
- **Phase 10:** Integrate Trivy and Infracost into the PR/CI validation workflow.
- **Phase 11:** Add optional Cloudflare DNS configuration (`shared/dns/`) once domain and API token are supplied.

---

## J. Final Outcome

- **Completed so far:** Phases 1–4 implemented and plans validated. AWS plan: 16 additions; Azure plan: 15 additions; neither stack applied.
- **Deployed:** Nothing deployed to AWS or Azure yet (`terraform apply` intentionally withheld pending approval).
- **Next Milestone:** Plan Phase 5 remote state design and bootstrap/recovery documentation. Keep the current local state intact until a reviewed and approved migration plan is ready.
