# App Service module

A Linux App Service plan and web app, private by default: HTTPS only, TLS 1.2, no FTP or basic auth publishing, public access off with a private endpoint, outbound VNet integration with all traffic routed through the VNet, managed identity, optional deployment slots and Application Insights.

## Usage

```hcl
module "app" {
  source              = "../../modules/app-service"
  name                = "app-shop-prod-euw-001"
  resource_group_name = "rg-shop-prod-euw-001"
  location            = "westeurope"

  sku_name     = "P1v3"
  worker_count = 3

  application_stack = { node_version = "20-lts" }
  health_check_path = "/healthz"

  app_settings = {
    DB_PASSWORD = "@Microsoft.KeyVault(SecretUri=${module.key_vault.vault_uri}secrets/db-password/)"
  }
  application_insights_connection_string = module.app_insights.connection_string

  slots = { staging = {} }

  virtual_network_subnet_id = module.spoke.subnet_ids["snet-app"]
  private_endpoint = {
    subnet_id            = module.spoke.subnet_ids["snet-private-endpoints"]
    private_dns_zone_ids = [module.private_dns_zones.ids["privatelink.azurewebsites.net"]]
  }

  log_analytics_workspace_id = module.log_analytics.id
}
```

To share a plan between apps, create it once and pass `service_plan_id = module.first_app.service_plan_id` to the other apps.

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `name` | Globally unique web app name | required |
| `service_plan_id` | Existing Linux plan, null creates `asp-<name>` | `null` |
| `sku_name` / `worker_count` / `zone_balancing_enabled` | Created plan | `P1v3` / `3` / `true` |
| `application_stack` | One of `docker_image_name`, `dotnet_version`, `java_version`, `node_version`, `php_version`, `python_version` | `null` |
| `always_on` | Keeps the app loaded | `true` |
| `health_check_path` / `health_check_eviction_time_in_min` | Health check | `null` / `10` |
| `app_settings` | App settings | `{}` |
| `connection_strings` | Map of name to `{ type, value }` | `{}` |
| `application_insights_connection_string` | Adds the Application Insights settings | `null` |
| `slots` | Map of slot name to `{ app_settings }` | `{}` |
| `virtual_network_subnet_id` | Subnet delegated to `Microsoft.Web/serverFarms` | `null` |
| `vnet_route_all_enabled` | All outbound traffic through the VNet | `true` |
| `user_assigned_identity_ids` | Extra user assigned identities | `[]` |
| `public_network_access_enabled` | Public access | `false` |
| `private_endpoint` | `{ subnet_id, private_dns_zone_ids }` | `null` |
| `log_analytics_workspace_id` | Diagnostics target | `null` |

Outputs: `id`, `name`, `default_hostname`, `principal_id`, `service_plan_id`, `slot_principal_ids`, `private_endpoint_ip`.

## Secure by default

- HTTPS only, TLS 1.2 minimum for the app and the SCM site, FTPS disabled.
- FTP and Web Deploy basic authentication disabled: deploy with Entra ID (for example a pipeline with OIDC).
- Public network access off. With `private_endpoint`, the app and each slot get a private endpoint.
- Outbound VNet integration with `vnet_route_all_enabled` and image pulls through the VNet.
- System assigned managed identity on the app and on each slot: use it with Key Vault references instead of secrets in settings.
- Zone balanced plan with 3 instances.
- With `log_analytics_workspace_id`, all log categories and metrics of the app go to Log Analytics.
