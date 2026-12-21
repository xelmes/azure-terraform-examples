# Key Vault module

A Key Vault that is private by default: no public access, Azure RBAC, purge protection, optional private endpoint and diagnostics.

## Usage

```hcl
module "key_vault" {
  source              = "../../modules/key-vault"
  name                = "kv-shop-prod-euw-001"
  resource_group_name = "rg-shop-prod-euw-001"
  location            = "westeurope"

  admin_principal_ids = [data.azurerm_client_config.current.object_id]

  private_endpoint = {
    subnet_id            = module.spoke.subnet_ids["snet-private-endpoints"]
    private_dns_zone_ids = [module.private_dns_zones.ids["privatelink.vaultcore.azure.net"]]
  }

  log_analytics_workspace_id = module.log_analytics.id
}
```

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `name` | Globally unique vault name, 3 to 24 characters | required |
| `sku_name` | `standard` or `premium` | `standard` |
| `soft_delete_retention_days` | 7 to 90 | `90` |
| `purge_protection_enabled` | Cannot be turned off once on | `true` |
| `public_network_access_enabled` | Public access | `false` |
| `admin_principal_ids` | Object IDs that get `Key Vault Administrator` | `[]` |
| `private_endpoint` | `{ subnet_id, private_dns_zone_ids }` | `null` |
| `log_analytics_workspace_id` | Diagnostics target | `null` |

Outputs: `id`, `name`, `vault_uri`, `private_endpoint_ip`.

## Secure by default

- Public network access off and a network ACL that denies by default (Azure services bypass only).
- Azure RBAC for secrets, keys and certificates, no access policies.
- Purge protection on, 90-day soft delete.
- With `log_analytics_workspace_id`, all log categories and metrics go to Log Analytics.

With public access off, secrets can only be read or written from a network that reaches the private endpoint. The control plane still works through Azure Resource Manager. After a destroy, the vault name stays reserved until the soft delete period ends.
