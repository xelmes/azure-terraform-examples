# Application Insights module

A workspace-based Application Insights that is private by default: Entra ID authentication only, no public ingestion or query, and an optional link to an existing Azure Monitor Private Link Scope (AMPLS).

## Usage

```hcl
module "app_insights" {
  source              = "../../modules/application-insights"
  name                = "appi-shop-prod-euw-001"
  resource_group_name = "rg-shop-prod-euw-001"
  location            = "westeurope"

  log_analytics_workspace_id = module.log_analytics.id
  ampls                      = module.log_analytics.private_link_scope

  sampling_percentage = 50
}
```

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `name` | Resource name | required |
| `log_analytics_workspace_id` | Workspace that stores the telemetry | required |
| `application_type` | `web`, `java`, `Node.JS`, `other`, ... | `web` |
| `retention_in_days` | 30, 60, 90, 120, 180, 270, 365, 550 or 730 | `90` |
| `daily_data_cap_in_gb` | Daily data cap | `100` |
| `sampling_percentage` | 0 to 100 | `100` |
| `local_authentication_disabled` | Refuse the instrumentation key alone | `true` |
| `internet_ingestion_enabled` | Accept telemetry from public networks | `false` |
| `internet_query_enabled` | Allow queries from public networks | `false` |
| `ampls` | `{ name, resource_group_name }` of an existing AMPLS | `null` |

Outputs: `id`, `name`, `app_id`, `connection_string` (sensitive).

## Secure by default

- Local authentication off: the SDK must use a managed identity with the `Monitoring Metrics Publisher` role on the resource.
- Public ingestion and query off: telemetry goes through the AMPLS private endpoint of the hub.

## Things to know

- With ingestion off and no AMPLS reachable from the app network, telemetry is dropped. Link the resource with `ampls` or turn `internet_ingestion_enabled` on.
- The daily cap is set on Application Insights. The workspace can have its own cap too: the lower one wins.
