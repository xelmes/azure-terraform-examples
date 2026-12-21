variable "name" {
  description = "Name of the Log Analytics workspace."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that holds the workspace."
  type        = string
}

variable "location" {
  description = "Azure region of the workspace."
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource of the module."
  type        = map(string)
  default     = {}
}

variable "sku" {
  description = "Pricing tier of the workspace."
  type        = string
  default     = "PerGB2018"

  validation {
    condition     = contains(["PerGB2018", "CapacityReservation", "LACluster"], var.sku)
    error_message = "The SKU must be PerGB2018, CapacityReservation or LACluster."
  }
}

variable "retention_in_days" {
  description = "How many days the data is kept (30 to 730)."
  type        = number
  default     = 30

  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "The retention must be between 30 and 730 days."
  }
}

variable "daily_quota_gb" {
  description = "Daily ingestion cap in GB. -1 means no cap."
  type        = number
  default     = -1

  validation {
    condition     = var.daily_quota_gb == -1 || var.daily_quota_gb > 0
    error_message = "The daily quota must be -1 (no cap) or greater than zero."
  }
}

variable "internet_ingestion_enabled" {
  description = "Accept data sent from public networks. Keep false when agents send data through the private link scope."
  type        = bool
  default     = false
}

variable "internet_query_enabled" {
  description = "Allow queries from public networks, including the Azure portal outside the private network."
  type        = bool
  default     = false
}

variable "private_endpoint" {
  description = "If set, creates an Azure Monitor Private Link Scope and its private endpoint. The zones must be privatelink.monitor.azure.com, privatelink.oms.opinsights.azure.com, privatelink.ods.opinsights.azure.com, privatelink.agentsvc.azure-automation.net and privatelink.blob.core.windows.net."
  type = object({
    subnet_id            = string
    private_dns_zone_ids = list(string)
  })
  default = null
}

variable "ampls_ingestion_access_mode" {
  description = "Ingestion access mode of the private link scope: PrivateOnly or Open."
  type        = string
  default     = "PrivateOnly"

  validation {
    condition     = contains(["PrivateOnly", "Open"], var.ampls_ingestion_access_mode)
    error_message = "The access mode must be PrivateOnly or Open."
  }
}

variable "ampls_query_access_mode" {
  description = "Query access mode of the private link scope: PrivateOnly or Open."
  type        = string
  default     = "PrivateOnly"

  validation {
    condition     = contains(["PrivateOnly", "Open"], var.ampls_query_access_mode)
    error_message = "The access mode must be PrivateOnly or Open."
  }
}

# Name and resource group, not the ID: they are known at plan time, so count works on a first apply.
variable "ampls" {
  description = "Existing Azure Monitor Private Link Scope to link the workspace to. Ignored when private_endpoint is set."
  type = object({
    name                = string
    resource_group_name = string
  })
  default = null
}
