# No default: the pipeline sets it from the stage name through TF_VAR_environment.
variable "environment" {
  description = "Environment of this deployment: dev, test, acc, uat or prod."
  type        = string
}

variable "workload" {
  description = "Short workload name used in every resource name."
  type        = string
  default     = "shop"
}

variable "location" {
  description = "Azure region of every resource."
  type        = string
  default     = "westeurope"
}

variable "hub_address_space" {
  description = "Address space of the hub VNet."
  type        = string
  default     = "10.0.0.0/22"
}

variable "spoke_address_space" {
  description = "Address space of the spoke VNet."
  type        = string
  default     = "10.1.0.0/22"
}

variable "admin_ssh_public_key" {
  description = "SSH public key of the VM administrator."
  type        = string
}

variable "budget_amount" {
  description = "Monthly budget of the spoke resource group, in the billing currency."
  type        = number
  default     = 500
}

variable "budget_start_date" {
  description = "First day of the budget, for example 2027-01-01T00:00:00Z."
  type        = string
}

variable "budget_alert_emails" {
  description = "E-mail addresses that receive the budget alerts."
  type        = list(string)
  default     = []
}
