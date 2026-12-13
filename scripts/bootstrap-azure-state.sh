#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: bootstrap-azure-state.sh <dev|prod> --create-storage

Required environment:
  AZURE_LOCATION                       Azure region for the state account.
  CLOUDBRIDGE_STATE_SUFFIX             4-8 lowercase letters/digits for globally unique account names.
  CLOUDBRIDGE_TFSTATE_ALLOWED_IP       Trusted IPv4 address/CIDR allowed through the storage firewall.

Creates an Azure resource group, locked-down StorageV2 account, versioning and
retention settings, one private container, and a firewall allow rule for the
specified client address. It does not assign roles or emit storage keys.
USAGE
}

if [[ $# -ne 2 || "$2" != "--create-storage" ]]; then
  usage >&2
  echo "No resources created. Pass --create-storage only after separate approval." >&2
  exit 2
fi

environment="$1"
case "$environment" in
  dev|prod) ;;
  *) usage >&2; exit 2 ;;
esac

: "${AZURE_LOCATION:?Set AZURE_LOCATION to the state account region.}"
: "${CLOUDBRIDGE_STATE_SUFFIX:?Set CLOUDBRIDGE_STATE_SUFFIX to 4-8 lowercase letters/digits.}"
: "${CLOUDBRIDGE_TFSTATE_ALLOWED_IP:?Set CLOUDBRIDGE_TFSTATE_ALLOWED_IP to your trusted IPv4 address/CIDR.}"

if [[ ! "$CLOUDBRIDGE_STATE_SUFFIX" =~ ^[a-z0-9]{4,8}$ ]]; then
  echo "CLOUDBRIDGE_STATE_SUFFIX must be 4-8 lowercase letters or digits." >&2
  exit 2
fi
if [[ ! "$CLOUDBRIDGE_TFSTATE_ALLOWED_IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}(/[0-9]{1,2})?$ ]]; then
  echo "CLOUDBRIDGE_TFSTATE_ALLOWED_IP must be an IPv4 address or CIDR." >&2
  exit 2
fi

subscription_id="$(az account show --query id --output tsv)"
subscription_suffix="${subscription_id//-/}"
subscription_suffix="${subscription_suffix: -8}"
environment_suffix="d"
[[ "$environment" == "prod" ]] && environment_suffix="p"
resource_group="cloudbridge-tfstate-${environment}"
storage_account="cbstate${CLOUDBRIDGE_STATE_SUFFIX}${subscription_suffix}${environment_suffix}"

echo "Creating/configuring Azure Blob state storage for ${environment}."
echo "Resource group: ${resource_group}; storage account: ${storage_account}"

az group create \
  --name "$resource_group" \
  --location "$AZURE_LOCATION" \
  --output none

az storage account create \
  --name "$storage_account" \
  --resource-group "$resource_group" \
  --location "$AZURE_LOCATION" \
  --kind StorageV2 \
  --sku Standard_LRS \
  --https-only true \
  --min-tls-version TLS1_2 \
  --allow-blob-public-access false \
  --allow-shared-key-access false \
  --default-action Deny \
  --output none

az storage account network-rule add \
  --resource-group "$resource_group" \
  --account-name "$storage_account" \
  --ip-address "$CLOUDBRIDGE_TFSTATE_ALLOWED_IP" \
  --output none

az storage account blob-service-properties update \
  --resource-group "$resource_group" \
  --account-name "$storage_account" \
  --enable-versioning true \
  --enable-delete-retention true \
  --delete-retention-days 30 \
  --enable-container-delete-retention true \
  --container-delete-retention-days 30 \
  --output none

az storage container create \
  --name tfstate \
  --account-name "$storage_account" \
  --auth-mode login \
  --public-access off \
  --output none

echo "Storage configured. No role assignments were created; the backend principal needs Storage Blob Data Contributor on this container."
echo "Use the matching backends/azure/${environment}.azurerm.tfbackend.example after replacing its placeholder."
