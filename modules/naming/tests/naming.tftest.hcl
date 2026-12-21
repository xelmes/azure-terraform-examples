# Run with: terraform init && terraform test (no Azure access needed).

run "standard_names" {
  command = plan

  variables {
    workload    = "shop"
    environment = "prod"
    location    = "westeurope"
  }

  assert {
    condition     = output.names.kv == "kv-shop-prod-euw-001"
    error_message = "Unexpected Key Vault name: ${output.names.kv}"
  }

  assert {
    condition     = output.names.rg == "rg-shop-prod-euw-001" && output.names.vnet == "vnet-shop-prod-euw-001"
    error_message = "Unexpected resource group or VNet name."
  }

  assert {
    condition     = output.names.st == "stshopprodeuw001" && output.names.cr == "crshopprodeuw001"
    error_message = "Storage and registry names must have no hyphen."
  }

  assert {
    condition     = output.base_name == "shop-prod-euw-001" && output.region_code == "euw"
    error_message = "Unexpected base name or region code."
  }

  assert {
    condition     = output.tags == { environment = "prod", workload = "shop", managed_by = "terraform" }
    error_message = "Unexpected tags."
  }
}

run "display_name_location" {
  command = plan

  variables {
    workload    = "shop"
    environment = "dev"
    location    = "North Europe"
    instance    = "002"
  }

  assert {
    condition     = output.names.app == "app-shop-dev-eun-002"
    error_message = "Display names must map to the same region code."
  }
}

# Longest inputs: names must still fit the Azure limits.
run "longest_inputs_fit_limits" {
  command = plan

  variables {
    workload    = "abcdefghij"
    environment = "test"
    location    = "eastus2"
    suffix      = "x9z8"
  }

  assert {
    condition     = can(regex("^[a-z0-9]{3,24}$", output.names.st))
    error_message = "Storage name breaks the limit: ${output.names.st}"
  }

  assert {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", output.names.kv)) && !strcontains(output.names.kv, "--")
    error_message = "Key Vault name breaks the limit: ${output.names.kv}"
  }

  assert {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", output.names.cr))
    error_message = "Registry name breaks the limit: ${output.names.cr}"
  }

  assert {
    condition     = length(output.names.vm_windows) <= 15
    error_message = "Windows VM name is longer than 15 characters: ${output.names.vm_windows}"
  }

  assert {
    condition     = endswith(output.names.st, "x9z8") && endswith(output.names.kv, "-x9z8") && endswith(output.names.app, "-x9z8")
    error_message = "The suffix must be kept on globally unique names."
  }

  assert {
    condition     = output.names.kv == "kv-ab-test-use2-001-x9z8" && output.names.st == "stabcdefgtestuse2001x9z8"
    error_message = "The workload must be the part that gets truncated."
  }

  assert {
    condition     = !endswith(output.names.rg, "x9z8")
    error_message = "The suffix is only for globally unique names."
  }
}

run "rejects_unknown_environment" {
  command = plan

  variables {
    workload    = "shop"
    environment = "staging"
    location    = "westeurope"
  }

  expect_failures = [var.environment]
}

run "rejects_unknown_location" {
  command = plan

  variables {
    workload    = "shop"
    environment = "dev"
    location    = "moon"
  }

  expect_failures = [output.region_code]
}

run "rejects_bad_workload" {
  command = plan

  variables {
    workload    = "Shop-App"
    environment = "dev"
    location    = "westeurope"
  }

  expect_failures = [var.workload]
}
