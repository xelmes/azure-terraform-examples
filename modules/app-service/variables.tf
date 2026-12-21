variable "name" {
  description = "Globally unique web app name (2 to 60 letters, digits and hyphens)."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{0,58}[a-zA-Z0-9]$", var.name))
    error_message = "The name must be 2 to 60 letters, digits and hyphens, and cannot start or end with a hyphen."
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
  description = "Subnet and private DNS zone (privatelink.azurewebsites.net) for the private endpoint. Null means no private endpoint."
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

variable "service_plan_id" {
  description = "Existing Linux App Service plan to use. Null creates a plan named asp-<name>."
  type        = string
  default     = null
}

variable "sku_name" {
  description = "SKU of the created plan, for example P0v3 or P1v3. Ignored when service_plan_id is set."
  type        = string
  default     = "P1v3"
}

variable "worker_count" {
  description = "Number of instances of the created plan. Zone balancing needs at least 2."
  type        = number
  default     = 3

  validation {
    condition     = var.worker_count >= 1
    error_message = "worker_count must be at least 1."
  }
}

variable "zone_balancing_enabled" {
  description = "Spreads the created plan instances across availability zones (Premium v3 and up, set at creation)."
  type        = bool
  default     = true
}

variable "virtual_network_subnet_id" {
  description = "Subnet delegated to Microsoft.Web/serverFarms for outbound VNet integration. Null means no integration."
  type        = string
  default     = null
}

variable "vnet_route_all_enabled" {
  description = "Sends all outbound traffic through the VNet, so it follows the hub routes and firewall."
  type        = bool
  default     = true
}

variable "application_stack" {
  description = "Runtime of the app: set one of docker_image_name, dotnet_version, java_version, node_version, php_version or python_version."
  type = object({
    docker_image_name   = optional(string)
    docker_registry_url = optional(string)
    dotnet_version      = optional(string)
    java_server         = optional(string)
    java_server_version = optional(string)
    java_version        = optional(string)
    node_version        = optional(string)
    php_version         = optional(string)
    python_version      = optional(string)
  })
  default = null
}

variable "container_registry_use_managed_identity" {
  description = "Pulls the container image with the app managed identity (grant it AcrPull)."
  type        = bool
  default     = false
}

variable "always_on" {
  description = "Keeps the app loaded. Not available on Free and Shared plans."
  type        = bool
  default     = true
}

variable "health_check_path" {
  description = "Path probed to take unhealthy instances out of rotation, for example /healthz. Null disables it."
  type        = string
  default     = null
}

variable "health_check_eviction_time_in_min" {
  description = "Minutes an instance can fail the health check before it is replaced (2 to 10)."
  type        = number
  default     = 10

  validation {
    condition     = var.health_check_eviction_time_in_min >= 2 && var.health_check_eviction_time_in_min <= 10
    error_message = "health_check_eviction_time_in_min must be between 2 and 10."
  }
}

variable "app_settings" {
  description = "App settings. Use Key Vault references (@Microsoft.KeyVault(...)) for secrets."
  type        = map(string)
  default     = {}
}

variable "connection_strings" {
  description = "Connection strings by name, with their type (SQLAzure, SQLServer, PostgreSQL, MySql, Custom...). Use Key Vault references for secrets."
  type = map(object({
    type  = string
    value = string
  }))
  default = {}
}

variable "application_insights_connection_string" {
  description = "Application Insights connection string. Null means no Application Insights settings."
  type        = string
  default     = null
  sensitive   = true
}

variable "user_assigned_identity_ids" {
  description = "User assigned identities to attach next to the system assigned one."
  type        = list(string)
  default     = []
}

variable "slots" {
  description = "Deployment slots by name, with their own extra app settings. They share the app configuration."
  type = map(object({
    app_settings = optional(map(string), {})
  }))
  default = {}
}
