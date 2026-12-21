variable "name" {
  description = "Globally unique server name (lowercase letters, digits and hyphens, 3 to 63 characters)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.name))
    error_message = "The name must be 3 to 63 lowercase letters, digits and hyphens, and cannot start or end with a hyphen."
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
  description = "Subnet and private DNS zone (privatelink.postgres.database.azure.com) for the private endpoint. Null means no private endpoint."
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

variable "postgresql_version" {
  description = "PostgreSQL major version."
  type        = string
  default     = "16"

  validation {
    condition     = contains(["13", "14", "15", "16", "17"], var.postgresql_version)
    error_message = "postgresql_version must be 13, 14, 15, 16 or 17."
  }
}

variable "sku_name" {
  description = "Compute SKU, tier prefix included (B_, GP_ or MO_), for example GP_Standard_D2ds_v5."
  type        = string
  default     = "GP_Standard_D2ds_v5"

  validation {
    condition     = can(regex("^(B|GP|MO)_", var.sku_name))
    error_message = "sku_name must start with B_, GP_ or MO_."
  }
}

variable "storage_mb" {
  description = "Storage size in MB, for example 32768 or 131072."
  type        = number
  default     = 32768
}

variable "auto_grow_enabled" {
  description = "Grows storage automatically when it is nearly full."
  type        = bool
  default     = true
}

variable "zone" {
  description = "Availability zone of the primary server. Null lets Azure choose."
  type        = string
  default     = null
}

variable "high_availability" {
  description = "Zone redundant standby. Null means no high availability. Not available on Burstable (B_) SKUs."
  type = object({
    standby_availability_zone = optional(string)
  })
  default = null
}

variable "backup_retention_days" {
  description = "Backup retention in days (7 to 35)."
  type        = number
  default     = 14

  validation {
    condition     = var.backup_retention_days >= 7 && var.backup_retention_days <= 35
    error_message = "backup_retention_days must be between 7 and 35."
  }
}

variable "geo_redundant_backup_enabled" {
  description = "Copies backups to the paired region. Set at creation only."
  type        = bool
  default     = true
}

variable "entra_admin" {
  description = "Entra ID principal that administers the server. Password logins are disabled."
  type = object({
    object_id      = string
    principal_name = string
    principal_type = optional(string, "Group")
  })

  validation {
    condition     = contains(["User", "Group", "ServicePrincipal"], var.entra_admin.principal_type)
    error_message = "entra_admin.principal_type must be User, Group or ServicePrincipal."
  }
}
