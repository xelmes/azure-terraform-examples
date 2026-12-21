variable "scope_id" {
  description = "ID of the management group, subscription or resource group where the policies are assigned."
  type        = string

  validation {
    condition = (
      can(regex("(?i)^/providers/Microsoft.Management/managementGroups/[^/]+$", var.scope_id)) ||
      can(regex("(?i)^/subscriptions/[^/]+(/resourceGroups/[^/]+)?$", var.scope_id))
    )
    error_message = "The scope must be a management group, subscription or resource group ID."
  }
}

variable "effect" {
  description = "Audit reports non compliant resources, Deny also blocks them."
  type        = string
  default     = "Audit"

  validation {
    condition     = contains(["Audit", "Deny"], var.effect)
    error_message = "The effect must be Audit or Deny."
  }
}

# Built-in Microsoft definitions. Remove an entry to skip that service.
variable "public_access_policy_definition_ids" {
  description = "Built-in policy definition GUIDs that deny public network access, by short service key."
  type        = map(string)
  default = {
    kv   = "405c5871-3e91-4644-8a63-58e19d68ff5b" # Azure Key Vault should disable public network access
    st   = "b2982f36-99f2-4db5-8eff-283140c09693" # Storage accounts should disable public network access
    sql  = "1b8ca024-1d5c-4dec-8995-b1a932b41780" # Public network access on Azure SQL Database should be disabled
    acr  = "0fdf0491-d080-4575-b627-ad0e843cba0f" # Public network access should be disabled for Container registries
    app  = "1b5ef780-c53c-4a64-87f3-bb9c8c8094ba" # App Service apps should disable public network access
    psql = "5e1de0e3-42cb-4ebc-a86d-61d0c619ca48" # Public network access should be disabled for PostgreSQL flexible servers
  }

  validation {
    condition     = alltrue([for k in keys(var.public_access_policy_definition_ids) : length(k) <= 14])
    error_message = "Keys must be 14 characters or fewer (assignment names are limited to 24)."
  }
}

variable "allowed_locations" {
  description = "Regions where resources may be created. Empty list skips the policy."
  type        = list(string)
  default     = []
}

variable "allowed_locations_policy_definition_id" {
  description = "Built-in policy definition GUID of Allowed locations."
  type        = string
  default     = "e56962a6-4747-49cd-b67b-bf8b01975c4c"
}

variable "required_tags" {
  description = "Tag names every resource must carry. One assignment per tag."
  type        = list(string)
  default     = []
}

variable "required_tag_policy_definition_id" {
  description = "Built-in policy definition GUID of Require a tag on resources."
  type        = string
  default     = "871b6d14-10aa-478d-b590-94f262ecfa99"
}

variable "not_scopes" {
  description = "Child scopes excluded from every assignment."
  type        = list(string)
  default     = []
}
