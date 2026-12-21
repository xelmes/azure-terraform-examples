variable "name" {
  description = "Globally unique storage account name (3 to 24 lowercase letters and digits)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "The name must be 3 to 24 lowercase letters and digits."
  }
}

variable "resource_group_name" {
  description = "Resource group of the storage account."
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

variable "account_kind" {
  description = "Account kind: StorageV2, BlockBlobStorage or FileStorage."
  type        = string
  default     = "StorageV2"

  validation {
    condition     = contains(["StorageV2", "BlockBlobStorage", "FileStorage"], var.account_kind)
    error_message = "account_kind must be StorageV2, BlockBlobStorage or FileStorage."
  }
}

variable "account_tier" {
  description = "Performance tier: Standard or Premium."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.account_tier)
    error_message = "account_tier must be Standard or Premium."
  }
}

variable "account_replication_type" {
  description = "Replication: LRS, ZRS, GRS, GZRS, RAGRS or RAGZRS."
  type        = string
  default     = "ZRS"

  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "GZRS", "RAGRS", "RAGZRS"], var.account_replication_type)
    error_message = "account_replication_type must be LRS, ZRS, GRS, GZRS, RAGRS or RAGZRS."
  }
}

variable "access_tier" {
  description = "Default blob access tier: Hot, Cool or Cold."
  type        = string
  default     = "Hot"

  validation {
    condition     = contains(["Hot", "Cool", "Cold"], var.access_tier)
    error_message = "access_tier must be Hot, Cool or Cold."
  }
}

variable "is_hns_enabled" {
  description = "Enables the hierarchical namespace (Data Lake Gen2). Not compatible with blob versioning."
  type        = bool
  default     = false
}

variable "public_network_access_enabled" {
  description = "Allows access from public networks. Keep false and use private endpoints."
  type        = bool
  default     = false
}

variable "versioning_enabled" {
  description = "Keeps previous versions of blobs."
  type        = bool
  default     = true
}

variable "blob_soft_delete_days" {
  description = "Days a deleted blob is kept (1 to 365)."
  type        = number
  default     = 14

  validation {
    condition     = var.blob_soft_delete_days >= 1 && var.blob_soft_delete_days <= 365
    error_message = "blob_soft_delete_days must be between 1 and 365."
  }
}

variable "container_soft_delete_days" {
  description = "Days a deleted container is kept (1 to 365)."
  type        = number
  default     = 14

  validation {
    condition     = var.container_soft_delete_days >= 1 && var.container_soft_delete_days <= 365
    error_message = "container_soft_delete_days must be between 1 and 365."
  }
}

variable "containers" {
  description = "Names of private blob containers to create."
  type        = list(string)
  default     = []
}

variable "private_endpoints" {
  description = "One private endpoint per sub-resource (blob, file, queue, table, dfs, web), each with its subnet and private DNS zone."
  type = map(object({
    subnet_id            = string
    private_dns_zone_ids = list(string)
  }))
  default = {}

  validation {
    condition     = alltrue([for k in keys(var.private_endpoints) : contains(["blob", "file", "queue", "table", "dfs", "web"], k)])
    error_message = "private_endpoints keys must be blob, file, queue, table, dfs or web."
  }
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace for diagnostic logs and metrics. Null means no diagnostics."
  type        = string
  default     = null
}
