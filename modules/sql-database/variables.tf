variable "name" {
  description = "Globally unique name of the Azure SQL logical server (lowercase letters, digits and hyphens, 1 to 63 characters)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$", var.name))
    error_message = "The name must be 1 to 63 lowercase letters, digits and hyphens, and cannot start or end with a hyphen."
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
  description = "Subnet and private DNS zone (privatelink.database.windows.net) for the private endpoint. Null means no private endpoint."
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

variable "entra_admin" {
  description = "Entra ID user or group that administers the server. SQL logins are disabled."
  type = object({
    login_username = string
    object_id      = string
  })
}

variable "minimum_tls_version" {
  description = "Minimum TLS version accepted by the server."
  type        = string
  default     = "1.2"

  validation {
    condition     = contains(["1.2", "1.3"], var.minimum_tls_version)
    error_message = "minimum_tls_version must be 1.2 or 1.3."
  }
}

variable "databases" {
  description = "Databases to create, by name."
  type = map(object({
    sku_name                  = optional(string, "GP_Gen5_2")
    max_size_gb               = optional(number, 32)
    zone_redundant            = optional(bool, false)
    backup_storage_redundancy = optional(string, "Geo")
    short_term_retention_days = optional(number, 7)
    backup_interval_in_hours  = optional(number, 12)
  }))
  default = {}

  validation {
    condition     = alltrue([for d in values(var.databases) : contains(["Geo", "GeoZone", "Local", "Zone"], d.backup_storage_redundancy)])
    error_message = "backup_storage_redundancy must be Geo, GeoZone, Local or Zone."
  }

  validation {
    condition     = alltrue([for d in values(var.databases) : d.short_term_retention_days >= 1 && d.short_term_retention_days <= 35])
    error_message = "short_term_retention_days must be between 1 and 35."
  }

  validation {
    condition     = alltrue([for d in values(var.databases) : contains([12, 24], d.backup_interval_in_hours)])
    error_message = "backup_interval_in_hours must be 12 or 24."
  }
}
