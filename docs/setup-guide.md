# CloudBridge Setup Guide

> Status: Phase 1 & Phase 2 setup documented. Additional sections (remote backends, Docker, Kubernetes, Atlantis, security/cost tooling) will be added in subsequent phases.

## 1. Prerequisites

Ensure the following tools are installed and verified:

- `git`
- `terraform` (`>= 1.10.0`)
- `aws` CLI
- `az` CLI
- `docker` (with running daemon)
- `kubectl` and `minikube` (or `kind`)
- `curl` and `jq`

## 2. Cloud Authentication

### AWS

Configure AWS CLI credentials (without storing credentials in the repository):

```bash
aws sts get-caller-identity
aws configure get region   # expected: ap-south-1
```

### Azure

Authenticate with Azure CLI and verify the active subscription:

```bash
az login
az account show --output table
```

Export the subscription ID dynamically before running Terraform against Azure stacks:

```bash
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
```

## 3. Formatting, Initialization, and Validation

```bash
terraform fmt -check -recursive

# AWS networking
cd aws/networking
terraform init
terraform validate

# Azure networking
cd ../../azure/networking
terraform init
terraform validate
```
