variable "workload" {
  description = "Short workload name, 2 to 10 lowercase letters or digits (for example shop)."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,9}$", var.workload))
    error_message = "workload must be 2 to 10 lowercase letters or digits and start with a letter."
  }
}

variable "environment" {
  description = "Environment, usually set by the pipeline stage: dev, test, acc, uat or prod."
  type        = string

  validation {
    condition     = contains(["dev", "test", "acc", "uat", "prod"], var.environment)
    error_message = "environment must be dev, test, acc, uat or prod."
  }
}

variable "location" {
  description = "Azure region, as a name (westeurope) or a display name (West Europe)."
  type        = string
}

variable "instance" {
  description = "Three digit instance number, to run several copies side by side."
  type        = string
  default     = "001"

  validation {
    condition     = can(regex("^[0-9]{3}$", var.instance))
    error_message = "instance must be three digits, for example 001."
  }
}

variable "suffix" {
  description = "Optional short suffix (1 to 4 lowercase letters or digits) added to globally unique names: st, kv, cr, app, sql, psql."
  type        = string
  default     = null

  validation {
    condition     = var.suffix == null || can(regex("^[a-z0-9]{1,4}$", var.suffix))
    error_message = "suffix must be 1 to 4 lowercase letters or digits."
  }
}
