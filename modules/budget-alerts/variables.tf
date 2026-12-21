variable "name" {
  description = "Name of the budget. The action group is named ag-<name>."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group that holds the action group."
  type        = string
}

variable "tags" {
  description = "Tags applied to the action group."
  type        = map(string)
  default     = {}
}

variable "scope_type" {
  description = "What scope_id points to: subscription or resource_group."
  type        = string
  default     = "subscription"

  validation {
    condition     = contains(["subscription", "resource_group"], var.scope_type)
    error_message = "scope_type must be subscription or resource_group."
  }
}

variable "scope_id" {
  description = "ID of the subscription (/subscriptions/<id>) or resource group (/subscriptions/<id>/resourceGroups/<name>) the budget watches."
  type        = string

  validation {
    condition     = can(regex("(?i)^/subscriptions/[^/]+(/resourceGroups/[^/]+)?$", var.scope_id))
    error_message = "The scope must be a subscription ID or a resource group ID."
  }
}

variable "amount" {
  description = "Budget amount per period, in the billing currency."
  type        = number

  validation {
    condition     = var.amount > 0
    error_message = "The amount must be greater than zero."
  }
}

variable "time_grain" {
  description = "Budget period: Monthly, Quarterly or Annually."
  type        = string
  default     = "Monthly"

  validation {
    condition     = contains(["Monthly", "Quarterly", "Annually"], var.time_grain)
    error_message = "The time grain must be Monthly, Quarterly or Annually."
  }
}

variable "start_date" {
  description = "First day of the budget, first day of a month in RFC 3339 format (for example 2027-01-01T00:00:00Z)."
  type        = string

  validation {
    condition     = can(regex("^\\d{4}-\\d{2}-01T00:00:00Z$", var.start_date))
    error_message = "The start date must be the first day of a month, for example 2027-01-01T00:00:00Z."
  }
}

variable "end_date" {
  description = "Optional end date in RFC 3339 format. Azure picks one when null."
  type        = string
  default     = null
}

variable "actual_thresholds" {
  description = "Percentages of the budget that trigger an alert on actual spend."
  type        = list(number)
  default     = [80, 100]

  validation {
    condition     = length(var.actual_thresholds) <= 5 && alltrue([for t in var.actual_thresholds : t > 0 && t <= 1000])
    error_message = "Use at most 5 thresholds, each between 0 and 1000."
  }
}

variable "forecasted_thresholds" {
  description = "Percentages of the budget that trigger an alert on forecasted spend."
  type        = list(number)
  default     = [100]

  validation {
    condition     = length(var.forecasted_thresholds) <= 5 && alltrue([for t in var.forecasted_thresholds : t > 0 && t <= 1000])
    error_message = "Use at most 5 thresholds, each between 0 and 1000."
  }
}

variable "alert_emails" {
  description = "E-mail addresses that receive the alerts."
  type        = list(string)
  default     = []
}

variable "webhook_urls" {
  description = "Webhook URLs that receive the alerts (for example a Teams or Logic App endpoint). They often hold a token: pass them from a secret store."
  type        = list(string)
  default     = []
  sensitive   = true
}

variable "action_group_short_name" {
  description = "Short name of the action group, shown in SMS and e-mails (12 characters max)."
  type        = string
  default     = "budget"

  validation {
    condition     = length(var.action_group_short_name) <= 12
    error_message = "The short name must be 12 characters or fewer."
  }
}
