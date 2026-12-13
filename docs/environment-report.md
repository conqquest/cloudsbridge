# CloudBridge Environment Verification Report

**Verified At:** 2026-12-13 11:38 IST (UTC+05:30)
**Workspace Path:** `/home/kalu/Coding/cloudsbridge`

> This is an environment snapshot from the original setup. Repository and Terraform implementation status were re-audited on this date; see [implementation-report.md](implementation-report.md). Account, tenant, and subscription identifiers are intentionally omitted.

---

## 1. Operating System

- **Distribution:** Arch Linux (rolling)
- **Kernel:** `Linux Kalu 7.3.5-arch1-1 #1 SMP PREEMPT_DYNAMIC Tue, 17 Nov 2026 22:28:33 +0000 x86_64 GNU/Linux`

---

## 2. Installed Tool Versions

| Tool | Status | Verified Version / Details |
|---|---|---|
| `git` | Installed & Working | `git version 2.56.1` |
| `docker` | Installed & Working | Client `29.10.1` (`build c48360f51c`), Server `29.10.0` (daemon running) |
| `terraform` | Installed & Working | `Terraform v1.16.0` |
| `aws` | Installed & Working | `aws-cli/1.46.1 Python/3.14.10 Linux/7.3.5-arch1-1 botocore/1.43.62` |
| `az` | Installed & Working | `azure-cli 2.90.0` (`azure-cli-core 2.90.0`) |
| `kubectl` | Installed & Working | `Client Version: v1.37.4`, `Kustomize Version: v5.8.1` |
| `minikube` | Installed & Working | `minikube version: v1.38.1` |
| `curl` | Installed & Working | `curl 8.24.0` |
| `jq` | Installed & Working | `jq-1.8.2` |
| `python3` | Installed & Working | `Python 3.14.10` |

---

## 3. Missing Dependencies (Required in Upcoming Phases)

| Tool | Status | Needed For | Notes |
|---|---|---|---|
| `tflint` | Not Installed | Phase 6 & 10 (Terraform linting) | Can be installed via `pacman`/`yay` or official binary |
| `checkov` | Not Installed | Phase 6 & 10 (IaC security scan) | Can be installed via `pip`/`pipx`/`uv` |
| `trivy` | Not Installed | Phase 10 (Container & IaC scan) | Can be installed via `pacman`/`yay` or official binary |
| `infracost` | Not Installed | Phase 10 (Cost estimation) | Can be installed via official script or `yay` |
| `kind` | Not Installed | Phase 8 (Optional alternative to `minikube`) | `minikube v1.38.1` is already installed for local K8s validation |

---

## 4. Cloud Authentication Verification

### AWS (`aws sts get-caller-identity`)

- **Status:** Authenticated (no credentials recorded in repository)
- **Identity details:** Omitted from this report; do not publish raw identity output.
- **Configured Default Region (`aws configure get region`):** `ap-south-1`

### Azure (`az account show --output table`)

- **Status:** Authenticated via Azure CLI
- **Environment:** `AzureCloud`
- **Subscription details:** Omitted from this report; active subscription was resolved dynamically for the Terraform plan.
- **Subscription State:** `Enabled` (`IsDefault: True`)
- **Available Target Regions Verified:** `centralindia` (`Central India`, `Physical`), `southindia` (`South India`, `Physical`)

---

## 5. Configuration Issues & Security Observations

1. **Broad IAM Privileges on AWS (`cli_arch`)**
   - `aws iam list-attached-user-policies --user-name cli_arch` shows `AdministratorAccess` and `AIDevOpsAgentFullAccess` attached.
   - **Risk:** Temporary development convenience only. Before production or shared CI/CD usage, replace `AdministratorAccess` with least-privilege scoped IAM policies (or IAM roles with short-lived credentials).
2. **AzureRM 4.x `ARM_SUBSCRIPTION_ID` Environment Variable**
   - `ARM_SUBSCRIPTION_ID` is not exported in the default shell session (`no`).
   - AzureRM `~> 4.0` requires `subscription_id` via provider config or `ARM_SUBSCRIPTION_ID`. The project avoids hardcoding subscription IDs by expecting `export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"` at runtime.
3. **Git Repository State (original snapshot is stale)**
   - Current audit: branch `main`, clean before audit documentation edits, four commits, and `origin` configured. See implementation report for current audit evidence.
4. **Directory Case Sensitivity**
   - The workspace path on disk is `/home/kalu/Coding/cloudsbridge` (capital `C` in `Coding`).
