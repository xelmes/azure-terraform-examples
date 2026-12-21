variable "name" {
  description = "Globally unique registry name (5 to 50 letters and digits)."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.name))
    error_message = "The name must be 5 to 50 letters and digits."
  }
}

variable "resource_group_name" {
  description = "Resource group of the resources."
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

variable "public_network_access_enabled" {
  description = "Allows access from public networks. Keep false and use the private endpoint."
  type        = bool
  default     = false
}

variable "private_endpoint" {
  description = "Subnet and private DNS zone (privatelink.azurecr.io) for the private endpoint. Null means no private endpoint."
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

variable "sku" {
  description = "Registry SKU. Premium is required for private endpoints, public access off, zone redundancy, retention and geo-replication."
  type        = string
  default     = "Premium"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "sku must be Basic, Standard or Premium."
  }
}

variable "zone_redundancy_enabled" {
  description = "Spreads the registry across availability zones (Premium, set at creation)."
  type        = bool
  default     = true
}

variable "retention_days" {
  description = "Days untagged manifests are kept before deletion (Premium only, 0 to 365)."
  type        = number
  default     = 7

  validation {
    condition     = var.retention_days >= 0 && var.retention_days <= 365
    error_message = "retention_days must be between 0 and 365."
  }
}

variable "georeplications" {
  description = "Extra regions the registry is replicated to (Premium only)."
  type = list(object({
    location                = string
    zone_redundancy_enabled = optional(bool, true)
  }))
  default = []
}
