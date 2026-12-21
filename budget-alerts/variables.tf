variable "location" {
  description = "Azure region of the resource group that holds the action group."
  type        = string
  default     = "westeurope"
}

variable "resource_group_name" {
  description = "Name of the resource group created for the action group."
  type        = string
}

variable "budget_name" {
  description = "Name of the subscription budget."
  type        = string
  default     = "budget-monthly"
}

variable "budget_amount" {
  description = "Monthly budget amount, in the billing currency of the subscription."
  type        = number

  validation {
    condition     = var.budget_amount > 0
    error_message = "The budget amount must be greater than zero."
  }
}

variable "start_date" {
  description = "First day of the budget period, in RFC 3339 format (must be the first day of a month, for example 2027-01-01T00:00:00Z)."
  type        = string

  validation {
    condition     = can(regex("^\\d{4}-\\d{2}-01T00:00:00Z$", var.start_date))
    error_message = "The start date must be the first day of a month, for example 2027-01-01T00:00:00Z."
  }
}

variable "alert_emails" {
  description = "E-mail addresses that receive the budget alerts."
  type        = list(string)

  validation {
    condition     = length(var.alert_emails) > 0
    error_message = "Provide at least one e-mail address."
  }
}

variable "actual_thresholds" {
  description = "Percentages of the budget that trigger an alert on actual spend."
  type        = list(number)
  default     = [80, 100]
}

variable "forecasted_thresholds" {
  description = "Percentages of the budget that trigger an alert on forecasted spend."
  type        = list(number)
  default     = [100]
}

variable "tags" {
  description = "Tags applied to the resource group and the action group."
  type        = map(string)
  default     = {}
}
