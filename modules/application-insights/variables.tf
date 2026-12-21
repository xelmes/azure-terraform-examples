variable "name" {
  description = "Name of the Application Insights resource."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that holds the resource."
  type        = string
}

variable "location" {
  description = "Azure region of the resource."
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource of the module."
  type        = map(string)
  default     = {}
}

variable "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace that stores the telemetry."
  type        = string
}

variable "application_type" {
  description = "Type of application monitored."
  type        = string
  default     = "web"

  validation {
    condition     = contains(["ios", "java", "MobileCenter", "Node.JS", "other", "phone", "store", "web"], var.application_type)
    error_message = "The application type must be ios, java, MobileCenter, Node.JS, other, phone, store or web."
  }
}

variable "retention_in_days" {
  description = "How many days the data is kept."
  type        = number
  default     = 90

  validation {
    condition     = contains([30, 60, 90, 120, 180, 270, 365, 550, 730], var.retention_in_days)
    error_message = "The retention must be 30, 60, 90, 120, 180, 270, 365, 550 or 730 days."
  }
}

variable "daily_data_cap_in_gb" {
  description = "Daily data cap in GB."
  type        = number
  default     = 100

  validation {
    condition     = var.daily_data_cap_in_gb > 0
    error_message = "The daily data cap must be greater than zero."
  }
}

variable "sampling_percentage" {
  description = "Percentage of telemetry kept (0 to 100)."
  type        = number
  default     = 100

  validation {
    condition     = var.sampling_percentage >= 0 && var.sampling_percentage <= 100
    error_message = "The sampling percentage must be between 0 and 100."
  }
}

variable "local_authentication_disabled" {
  description = "Refuse telemetry sent with the instrumentation key alone. Apps must authenticate with Entra ID."
  type        = bool
  default     = true
}

variable "internet_ingestion_enabled" {
  description = "Accept telemetry sent from public networks."
  type        = bool
  default     = false
}

variable "internet_query_enabled" {
  description = "Allow queries from public networks."
  type        = bool
  default     = false
}

# Name and resource group, not the ID: they are known at plan time, so count works on a first apply.
variable "ampls" {
  description = "Existing Azure Monitor Private Link Scope to link the resource to, for example the private_link_scope output of the log-analytics module."
  type = object({
    name                = string
    resource_group_name = string
  })
  default = null
}
