output "names" {
  description = "Name of each resource type, by CAF abbreviation (rg, vnet, kv, st, ...), plus vm_windows for 15 character Windows names."
  value       = local.names

  # Fail the plan rather than let Azure reject a name at apply time.
  precondition {
    condition     = can(regex("^[a-z0-9]{3,24}$", local.st))
    error_message = "Storage account name ${local.st} breaks the 3 to 24 lowercase letters and digits rule."
  }

  precondition {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}[a-z0-9]$", local.kv)) && !strcontains(local.kv, "--")
    error_message = "Key Vault name ${local.kv} breaks the 3 to 24 characters rule."
  }

  precondition {
    condition     = can(regex("^[a-z0-9]{5,50}$", local.cr))
    error_message = "Container registry name ${local.cr} breaks the 5 to 50 letters and digits rule."
  }

  precondition {
    condition     = length(local.vm_windows) <= 15
    error_message = "Windows VM name ${local.vm_windows} is longer than 15 characters."
  }
}

output "base_name" {
  description = "<workload>-<env>-<region>-<instance>, for modules that add their own prefix (hub-network, spoke-network)."
  value       = local.base
}

output "region_code" {
  description = "Short code of the region, for example euw."
  value       = local.region

  # Terraform 1.6 validations cannot read locals, so the region check lives here.
  precondition {
    condition     = contains(keys(local.region_codes), local.location)
    error_message = "Unknown region ${var.location}: add it to region_codes in modules/naming/main.tf."
  }
}

output "tags" {
  description = "Base tags to merge into every resource."
  value = {
    environment = var.environment
    workload    = var.workload
    managed_by  = "terraform"
  }
}
