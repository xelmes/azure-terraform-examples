# Container registry module

An Azure Container Registry that is private by default: Premium SKU, no public access, no admin user, zone redundancy, retention of untagged manifests, optional geo-replication, private endpoint and diagnostics.

## Usage

```hcl
module "acr" {
  source              = "../../modules/container-registry"
  name                = "crshopprodeuw001"
  resource_group_name = "rg-shop-prod-euw-001"
  location            = "westeurope"

  georeplications = [{ location = "northeurope" }]

  private_endpoint = {
    subnet_id            = module.spoke.subnet_ids["snet-private-endpoints"]
    private_dns_zone_ids = [module.private_dns_zones.ids["privatelink.azurecr.io"]]
  }

  log_analytics_workspace_id = module.log_analytics.id
}
```

Grant `AcrPull` to the managed identity of your workload with an `azurerm_role_assignment` on `module.acr.id`.

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `name` | Globally unique, 5 to 50 letters and digits | required |
| `sku` | `Basic`, `Standard` or `Premium` | `Premium` |
| `zone_redundancy_enabled` | Zone redundant registry (set at creation) | `true` |
| `retention_days` | Retention of untagged manifests | `7` |
| `georeplications` | List of `{ location, zone_redundancy_enabled }` | `[]` |
| `public_network_access_enabled` | Public access | `false` |
| `private_endpoint` | `{ subnet_id, private_dns_zone_ids }` | `null` |
| `log_analytics_workspace_id` | Diagnostics target | `null` |

Outputs: `id`, `name`, `login_server`, `private_endpoint_ip`.

## Secure by default

- Premium SKU, the only one that supports private endpoints and turning public access off. A precondition stops the plan if a lower SKU is combined with these settings.
- Admin user and anonymous pull disabled: access goes through Entra ID and Azure RBAC.
- Image export blocked while public access is off.
- With `log_analytics_workspace_id`, all log categories and metrics go to Log Analytics.

With geo-replication, the private endpoint gets one extra private IP per region for the data endpoints. The DNS zone group registers all of them, and `private_endpoint_ip` returns the first one.
