# SQL database module

An Azure SQL logical server with its databases, private by default: Entra ID authentication only, TLS 1.2, no public access, optional private endpoint, audit and diagnostics in Log Analytics.

## Usage

```hcl
module "sql" {
  source              = "../../modules/sql-database"
  name                = "sql-shop-prod-euw-001"
  resource_group_name = "rg-shop-prod-euw-001"
  location            = "westeurope"

  entra_admin = {
    login_username = "sql-admins"
    object_id      = var.sql_admins_group_object_id
  }

  databases = {
    app = {
      sku_name                  = "GP_Gen5_2"
      max_size_gb               = 64
      zone_redundant            = true
      backup_storage_redundancy = "GeoZone"
      short_term_retention_days = 14
    }
  }

  private_endpoint = {
    subnet_id            = module.spoke.subnet_ids["snet-private-endpoints"]
    private_dns_zone_ids = [module.private_dns_zones.ids["privatelink.database.windows.net"]]
  }

  log_analytics_workspace_id = module.log_analytics.id
}
```

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `name` | Globally unique server name | required |
| `entra_admin` | `{ login_username, object_id }` of the Entra ID admin (a group is best) | required |
| `minimum_tls_version` | `1.2` or `1.3` | `1.2` |
| `databases` | Map of name to `{ sku_name, max_size_gb, zone_redundant, backup_storage_redundancy, short_term_retention_days, backup_interval_in_hours }` | `{}` |
| `public_network_access_enabled` | Public access | `false` |
| `private_endpoint` | `{ subnet_id, private_dns_zone_ids }` | `null` |
| `log_analytics_workspace_id` | Audit and diagnostics target | `null` |

Database defaults: `GP_Gen5_2`, 32 GB, not zone redundant, `Geo` backup storage, 7-day point-in-time restore, differential backup every 12 hours.

Outputs: `id`, `name`, `fqdn`, `principal_id`, `database_ids`, `private_endpoint_ip`.

## Secure by default

- Entra ID authentication only (`azuread_authentication_only = true`): no SQL login or password.
- TLS 1.2 minimum, public network access off.
- With `log_analytics_workspace_id`, server audit events (`SQLSecurityAuditEvents`) and all database logs and metrics go to Log Analytics.
