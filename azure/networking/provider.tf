terraform {
  required_version = ">= 1.10.0, < 2.0.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}

  # Authenticate via Azure CLI (`az login`).
  # Supply the subscription ID via ARM_SUBSCRIPTION_ID environment variable
  # (e.g., export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)")
  # or via TF_VAR_subscription_id without hardcoding it in source control.
  use_cli         = true
  subscription_id = var.subscription_id
}
