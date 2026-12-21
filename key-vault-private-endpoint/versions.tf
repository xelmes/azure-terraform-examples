terraform {
  required_version = ">= 1.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.42" # older 4.x releases lack rbac_authorization_enabled
    }
  }
}

provider "azurerm" {
  features {}
}
