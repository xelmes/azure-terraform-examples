# PostgreSQL flexible server module

An Azure Database for PostgreSQL flexible server, private by default: reached through a private endpoint, Entra ID authentication only, TLS 1.2, geo-redundant backups, optional zone redundant high availability and diagnostics.

## Usage

```hcl
module "postgres" {
  source              = "../../modules/postgresql-flexible"
  name                = "psql-shop-prod-euw-001"
  resource_group_name = "rg-shop-prod-euw-001"
  location            = "westeurope"

  sku_name          = "GP_Standard_D2ds_v5"
  zone              = "1"
  high_availability = { standby_availability_zone = "2" }

  entra_admin = {
    object_id      = var.pg_admins_group_object_id
    principal_name = "pg-admins"
  }

  private_endpoint = {
    subnet_id            = module.spoke.subnet_ids["snet-private-endpoints"]
    private_dns_zone_ids = [module.private_dns_zones.ids["privatelink.postgres.database.azure.com"]]
  }

  log_analytics_workspace_id = module.log_analytics.id
}
```

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `name` | Globally unique server name | required |
| `entra_admin` | `{ object_id, principal_name, principal_type }` (`User`, `Group` or `ServicePrincipal`) | required |
| `postgresql_version` | `13` to `17` | `16` |
| `sku_name` | Compute SKU with tier prefix | `GP_Standard_D2ds_v5` |
| `storage_mb` / `auto_grow_enabled` | Storage | `32768` / `true` |
| `zone` | Primary availability zone | `null` |
| `high_availability` | `{ standby_availability_zone }`, null for none | `null` |
| `backup_retention_days` | 7 to 35 | `14` |
| `geo_redundant_backup_enabled` | Backups in the paired region (set at creation) | `true` |
| `public_network_access_enabled` | Public access | `false` |
| `private_endpoint` | `{ subnet_id, private_dns_zone_ids }` | `null` |
| `log_analytics_workspace_id` | Diagnostics target | `null` |

Outputs: `id`, `name`, `fqdn`, `private_endpoint_ip`.

## Secure by default

- Private endpoint networking (not VNet injection), public network access off.
- Entra ID authentication only, password logins disabled.
- TLS 1.2 minimum, secure transport required.
- Geo-redundant backups, 14-day retention.
- With `log_analytics_workspace_id`, all log categories and metrics go to Log Analytics.

Geo-redundant backup is not available in every region; set `geo_redundant_backup_enabled = false` where it is not.
