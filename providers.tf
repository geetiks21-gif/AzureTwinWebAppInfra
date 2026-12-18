terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.90"
    }
  }

  # Local state by default so this template runs standalone out of the box.
  # To use remote state instead, uncomment and fill in the backend block below,
  # then run `terraform init -migrate-state`.
  #
  # backend "azurerm" {
  #   resource_group_name  = "<state-resource-group>"
  #   storage_account_name = "<state-storage-account>"
  #   container_name       = "<state-container>"
  #   key                  = "twin-webapp-infra.tfstate"
  # }
}

# Credentials are never hardcoded here. The azurerm provider reads them from the
# standard ARM_SUBSCRIPTION_ID / ARM_TENANT_ID / ARM_CLIENT_ID / ARM_CLIENT_SECRET
# environment variables, which Launch-Infra.ps1 loads from your local .env file.
provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
  }
}

data "azurerm_client_config" "current" {}
