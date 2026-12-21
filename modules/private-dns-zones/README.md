# private-dns-zones

Creates the `privatelink.*` private DNS zones once, in the hub, and links them to the VNets you pass. Service modules and the `private-endpoint` module then register their endpoints in these zones.

## Usage

```hcl
module "private_dns_zones" {
  source = "../../modules/private-dns-zones"

  resource_group_name = "rg-hub-prod-euw-001"
  virtual_network_ids = {
    hub = module.hub.vnet_id
  }
}

# module.private_dns_zones.ids["privatelink.blob.core.windows.net"]
```

Link the hub VNet at least. When spokes use the hub firewall as DNS proxy (or a DNS resolver in the hub), the hub link is enough. Link a spoke directly only when it uses Azure DNS itself.

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `resource_group_name` | Resource group of the zones. | required |
| `zone_names` | Zones to create. | Key Vault, Storage (blob, file, queue, table, dfs), SQL, ACR, App Service, Cosmos DB, PostgreSQL flexible, Event Hubs and Service Bus, Azure Monitor |
| `virtual_network_ids` | Map of short key to VNet ID. Each VNet is linked to every zone. | `{}` |

Output: `ids`, a map of zone name to zone ID.

## Security by default

- Auto-registration is off on every link: only private endpoints write records.
- One set of zones for the whole topology avoids split DNS between spokes.
- Azure Monitor private link also needs `privatelink.blob.core.windows.net`, which is in the default list.
