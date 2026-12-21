# Naming module

Builds the name of every resource from the workload, the environment and the region, following the Microsoft Cloud Adoption Framework abbreviations. It creates no Azure resource and needs no provider.

Format: `<abbr>-<workload>-<env>-<region>-<instance>`, for example `kv-shop-prod-euw-001`.

## Usage

```hcl
module "naming" {
  source      = "../../modules/naming"
  workload    = "shop"
  environment = var.environment # set by the pipeline stage through TF_VAR_environment
  location    = "westeurope"
}

resource "azurerm_resource_group" "this" {
  name     = module.naming.names.rg # rg-shop-dev-euw-001
  location = "westeurope"
  tags     = module.naming.tags
}
```

## Inputs

| Name | Description | Default |
| --- | --- | --- |
| `workload` | 2 to 10 lowercase letters or digits | required |
| `environment` | `dev`, `test`, `acc`, `uat` or `prod` | required |
| `location` | Region name (`westeurope`) or display name (`West Europe`) | required |
| `instance` | Three digits | `"001"` |
| `suffix` | 1 to 4 lowercase letters or digits, added to globally unique names | `null` |

## Outputs

| Name | Description |
| --- | --- |
| `names` | Object with one name per resource type (see below) |
| `base_name` | `<workload>-<env>-<region>-<instance>`, for modules that add their own prefix (`hub-network`, `spoke-network`) |
| `region_code` | Short region code, for example `euw` |
| `tags` | `environment`, `workload` and `managed_by = "terraform"` |

## Names

Standard format: `rg`, `vnet`, `snet`, `nsg`, `rt`, `peer`, `afw`, `afwp`, `pip`, `vgw`, `pe`, `sqldb`, `asp`, `vm`, `nic`, `osdisk`, `log`, `appi`, `ampls`, `ag`, `budget`.

Globally unique names take the optional suffix:

| Key | Rule | Example (`shop`, `prod`, `westeurope`, suffix `a1b2`) |
| --- | --- | --- |
| `app`, `sql`, `psql` | Standard format, then `-<suffix>` | `app-shop-prod-euw-001-a1b2` |
| `kv` | 3 to 24 characters | `kv-sho-prod-euw-001-a1b2` (workload cut to fit) |
| `st` | 3 to 24 lowercase letters and digits, no hyphen | `stshopprodeuw001a1b2` |
| `cr` | 5 to 50 letters and digits, no hyphen | `crshopprodeuw001a1b2` |
| `vm_windows` | 15 characters max, no suffix | `vmshoprodeuw001` (workload cut to fit) |

When a name is too long, only the workload is cut: environment, region, instance and suffix stay whole. The output preconditions stop the plan if a name still breaks an Azure rule.

A stable suffix can come from the subscription, for example `substr(sha1(data.azurerm_client_config.current.subscription_id), 0, 4)`: it stays the same between runs and differs between subscriptions.

## Region codes

Area, then cardinal point: `westeurope` `euw`, `northeurope` `eun`, `francecentral` `frc`, `francesouth` `frs`, `germanywestcentral` `gwc`, `belgiumcentral` `bec`, `swedencentral` `sec`, `switzerlandnorth` `chn`, `uksouth` `uks`, `ukwest` `ukw`, `eastus` `use`, `eastus2` `use2`, `westus` `usw`, and more in [main.tf](main.tf). Add a line there for a new region.

## Tests

```sh
terraform init
terraform test
```

The tests in [tests/](tests/) check the names, the length limits with the longest inputs, and the rejected values. They need no Azure access.
