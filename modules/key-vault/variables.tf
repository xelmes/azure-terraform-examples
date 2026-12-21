variable "name" {
  description = "Globally unique Key Vault name (3 to 24 characters, letters, digits and hyphens)."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", var.name))
    error_message = "The name must be 3 to 24 characters, start with a letter, end with a letter or digit, and contain only letters, digits and hyphens."
  }
}

variable "resource_group_name" {
  description = "Resource group of the Key Vault."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}

variable "sku_name" {
  description = "Key Vault SKU: standard, or premium for HSM-backed keys."
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["standard", "premium"], var.sku_name)
    error_message = "sku_name must be standard or premium."
  }
}

variable "soft_delete_retention_days" {
  description = "Days a deleted vault or object is kept before it can be purged (7 to 90)."
  type        = number
  default     = 90

  validation {
    condition     = var.soft_delete_retention_days >= 7 && var.soft_delete_retention_days <= 90
    error_message = "soft_delete_retention_days must be between 7 and 90."
  }
}

variable "purge_protection_enabled" {
  description = "Blocks purging before the soft delete period ends. Cannot be turned off once on."
  type        = bool
  default     = true
}

variable "public_network_access_enabled" {
  description = "Allows access from public networks. Keep false and use the private endpoint."
  type        = bool
  default     = false
}

variable "admin_principal_ids" {
  description = "Object IDs that get the Key Vault Administrator role on the vault."
  type        = list(string)
  default     = []
}

variable "private_endpoint" {
  description = "Subnet and private DNS zone (privatelink.vaultcore.azure.net) for the private endpoint. Null means no private endpoint."
  type = object({
    subnet_id            = string
    private_dns_zone_ids = list(string)
  })
  default = null
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace for diagnostic logs and metrics. Null means no diagnostics."
  type        = string
  default     = null
}
