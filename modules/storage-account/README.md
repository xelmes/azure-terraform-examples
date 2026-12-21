# Storage account module

A storage account that is private by default: no public access, no shared keys, one private endpoint per sub-resource, blob versioning and soft delete, optional diagnostics.

## Usage

```hcl
module "storage" {
  source              = "../../modules/storage-account"
  name                = "stshopprodeuw001"
  resource_group_name = "rg-shop-prod-euw-001"
  location            = "westeurope"

  account_replication_type = "ZRS"
  containers               = ["uploads", "exports"]

  private_endpoints = {
    blob = {
      subnet_id            = module.spoke.subnet_ids["snet-private-endpoints"]
      private_dns_zone_ids = [module.private_dns_zones.ids["privatelink.blob.core.windows.net"]]
    }
    file = {
      subnet_id            = module.spoke.subnet_ids["snet-private-endpoints"]
      private_dns_zone_ids = [module.private_dns_zones.ids["privatelink.file.core.windows.net"]]
    }
  }

  log_analytics_workspace_id = module.log_analytics.id
}
```

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `name` | Globally unique, 3 to 24 lowercase letters and digits | required |
| `account_kind` | `StorageV2`, `BlockBlobStorage` or `FileStorage` | `StorageV2` |
| `account_tier` | `Standard` or `Premium` | `Standard` |
| `account_replication_type` | `LRS`, `ZRS`, `GRS`, `GZRS`, `RAGRS` or `RAGZRS` | `ZRS` |
| `access_tier` | `Hot`, `Cool` or `Cold` | `Hot` |
| `is_hns_enabled` | Data Lake Gen2 (turn versioning off) | `false` |
| `versioning_enabled` | Blob versioning | `true` |
| `blob_soft_delete_days` / `container_soft_delete_days` | Soft delete retention | `14` |
| `containers` | Private blob containers | `[]` |
| `private_endpoints` | Map of sub-resource to `{ subnet_id, private_dns_zone_ids }` | `{}` |
| `public_network_access_enabled` | Public access | `false` |
| `log_analytics_workspace_id` | Diagnostics target | `null` |

Outputs: `id`, `name`, `primary_blob_endpoint`, `private_endpoint_ip` (map by sub-resource).

## Secure by default

- Public network access off and network rules that deny by default.
- Shared keys disabled: access goes through Entra ID and Azure RBAC only.
- HTTPS only, TLS 1.2 minimum, no anonymous blob access, private containers.
- Blob versioning and soft delete for blobs and containers.
- With `log_analytics_workspace_id`, logs of each data service and transaction metrics go to Log Analytics.

Because shared keys are off, set `storage_use_azuread = true` in the `azurerm` provider block. Terraform also needs network access to the private endpoints (a runner inside the VNet, for example) to read the data plane.
