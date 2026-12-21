terraform {
  required_version = ">= 1.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.42"
    }
  }

  # Partial backend: the pipeline passes the state storage of each environment with -backend-config.
  backend "azurerm" {}
}

# The subscription comes from ARM_SUBSCRIPTION_ID, set by the pipeline or your shell.
provider "azurerm" {
  features {}
  storage_use_azuread = true
}
