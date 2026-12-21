# private-endpoint

Generic private endpoint for Azure services that have no dedicated module in this repository. It connects one sub-resource of a target to a subnet and registers the IP in the private DNS zones you pass.

## Usage

```hcl
module "pe_storage_blob" {
  source = "../../modules/private-endpoint"

  name                 = "stshopprodeuw001-blob"
  resource_group_name  = "rg-shop-prod-euw-001"
  location             = "westeurope"
  target_resource_id   = module.storage.id
  subresource_name     = "blob"
  subnet_id            = module.spoke.subnet_ids["snet-private-endpoints"]
  private_dns_zone_ids = [module.private_dns_zones.ids["privatelink.blob.core.windows.net"]]
}
```

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `name` | Base name: the endpoint is `pe-<name>`, the connection `psc-<name>`, the NIC `nic-pe-<name>`. | required |
| `target_resource_id` | ID of the resource to reach privately. | required |
| `subresource_name` | Sub-resource (group ID) of the target, such as `blob`, `vault`, `sqlServer`, `registry`, `sites`. | required |
| `subnet_id` | Subnet that hosts the endpoint. | required |
| `private_dns_zone_ids` | Zones where the endpoint IP is registered (from the `private-dns-zones` module). | `[]` |

Outputs: `id`, `name`, `private_endpoint_ip`.

## Security by default

- The connection is approved automatically only when the caller has rights on the target (`is_manual_connection = false`).
- The DNS zones are not created here: they live once in the hub (`private-dns-zones` module).
- A private endpoint does not close the public endpoint of the target. Turn off public network access on the target service itself.
