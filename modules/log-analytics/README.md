# Log Analytics module

A Log Analytics workspace that is private by default: no shared keys, no public ingestion or query, and an optional Azure Monitor Private Link Scope (AMPLS) with its private endpoint.

## Usage

```hcl
module "log_analytics" {
  source              = "../../modules/log-analytics"
  name                = "log-hub-prod-euw-001"
  resource_group_name = "rg-hub-prod-euw-001"
  location            = "westeurope"

  retention_in_days = 30
  daily_quota_gb    = 5

  private_endpoint = {
    subnet_id = module.hub.subnet_ids["private_endpoints"]
    private_dns_zone_ids = [
      module.private_dns_zones.ids["privatelink.monitor.azure.com"],
      module.private_dns_zones.ids["privatelink.oms.opinsights.azure.com"],
      module.private_dns_zones.ids["privatelink.ods.opinsights.azure.com"],
      module.private_dns_zones.ids["privatelink.agentsvc.azure-automation.net"],
      module.private_dns_zones.ids["privatelink.blob.core.windows.net"],
    ]
  }
}
```

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `name` | Workspace name | required |
| `sku` | `PerGB2018`, `CapacityReservation` or `LACluster` | `PerGB2018` |
| `retention_in_days` | 30 to 730 | `30` |
| `daily_quota_gb` | Daily ingestion cap, `-1` for no cap | `-1` |
| `internet_ingestion_enabled` | Accept data from public networks | `false` |
| `internet_query_enabled` | Allow queries from public networks | `false` |
| `private_endpoint` | `{ subnet_id, private_dns_zone_ids }`, creates the AMPLS and its endpoint | `null` |
| `ampls` | `{ name, resource_group_name }` of an existing AMPLS to link the workspace to, when `private_endpoint` is `null` | `null` |
| `ampls_ingestion_access_mode` | `PrivateOnly` or `Open` | `PrivateOnly` |
| `ampls_query_access_mode` | `PrivateOnly` or `Open` | `PrivateOnly` |

Outputs: `id`, `name`, `workspace_id`, `private_link_scope_id`, `private_link_scope` (`{ name, resource_group_name }`, for the `ampls` input of other modules), `private_endpoint_ip`.

## Secure by default

- Local authentication off: agents and users authenticate with Entra ID.
- Public ingestion and public query off.
- With `private_endpoint`, the scope runs in `PrivateOnly` mode: clients on the linked network can only reach Azure Monitor resources that are in the scope.

## Things to know

- With public query off and no private endpoint, the portal can only query the workspace from a network that reaches an AMPLS. Turn `internet_query_enabled` on if you have no private path yet.
- Azure Monitor private DNS zones are shared by the whole network. Use one AMPLS per hub (DNS boundary), not one per workspace. If you already have one, leave `private_endpoint` at `null` and pass it in `ampls`.
- The endpoint also uses the `privatelink.blob.core.windows.net` zone, for the agent solution packs storage.
