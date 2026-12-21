variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "westeurope"
}

variable "resource_group_name" {
  description = "Name of the resource group created by this example."
  type        = string
}

variable "key_vault_name" {
  description = "Globally unique Key Vault name (3 to 24 characters, letters, digits and hyphens)."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", var.key_vault_name))
    error_message = "The Key Vault name must be 3 to 24 characters, start with a letter, end with a letter or digit, and contain only letters, digits and hyphens."
  }
}

variable "vnet_address_space" {
  description = "Address space of the virtual network."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "private_endpoint_subnet_prefix" {
  description = "Address prefix of the subnet that hosts the private endpoint."
  type        = string
  default     = "10.10.1.0/24"
}

variable "log_retention_days" {
  description = "Retention of the Log Analytics workspace, in days."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags applied to every resource."
  type        = map(string)
  default     = {}
}
