# spoke-network

Spoke VNet of a hub and spoke topology: subnets with one NSG each, an optional default route to the hub firewall, peering in both directions and diagnostics sent to Log Analytics.

## Usage

```hcl
module "spoke" {
  source = "../../modules/spoke-network"

  name                = "shop-prod-euw-001"
  resource_group_name = "rg-shop-prod-euw-001"
  location            = "westeurope"
  address_space       = ["10.1.0.0/22"]

  subnets = {
    "snet-app" = {
      address_prefixes = ["10.1.0.0/24"]
      delegation = {
        name         = "app-service"
        service_name = "Microsoft.Web/serverFarms"
      }
    }
    "snet-private-endpoints" = {
      address_prefixes = ["10.1.1.0/24"]
      nsg_rules = [{
        name                       = "AllowHttpsFromApp"
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        destination_port_range     = "443"
        source_address_prefixes    = ["10.1.0.0/24"]
        destination_address_prefix = "*"
      }]
    }
  }

  firewall_private_ip    = module.hub.firewall_private_ip
  route_to_firewall      = true
  use_firewall_dns_proxy = true

  hub_vnet_id             = module.hub.vnet_id
  hub_vnet_name           = module.hub.vnet_name
  hub_resource_group_name = "rg-hub-prod-euw-001"

  log_analytics_workspace_id = module.log_analytics.id
}
```

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `address_space` | Address space of the spoke VNet. | required |
| `subnets` | Map of subnet name to prefixes, `service_endpoints`, `private_endpoint_network_policies`, `default_outbound_access_enabled`, `delegation` and `nsg_rules`. | required |
| `firewall_private_ip` | Hub firewall IP, used by `route_to_firewall` and `use_firewall_dns_proxy`. | `null` |
| `route_to_firewall` | Route `0.0.0.0/0` from every subnet to the firewall. | `false` |
| `use_firewall_dns_proxy` | Point the VNet DNS servers to the firewall DNS proxy. | `false` |
| `hub_vnet_id`, `hub_vnet_name`, `hub_resource_group_name` | Hub VNet to peer with. | required |
| `use_remote_gateways` | Use the hub gateway (and allow gateway transit on the hub side). | `false` |
| `log_analytics_workspace_id` | Workspace for VNet and NSG diagnostics. | `null` |

Outputs: `vnet_id`, `vnet_name`, `subnet_ids`, `nsg_ids`, `route_table_id`.

The hub to spoke peering is created in the hub resource group with the same provider, so the hub must be in the same subscription (or pass a provider that can write there).

## Security by default

- Every subnet has an NSG with an explicit `DenyInternetInbound` rule at priority 4096, below all custom rules.
- Subnets have no default outbound internet access.
- With `firewall_private_ip`, all outbound traffic goes through the hub firewall and gateway route propagation is off, so on-premises routes cannot bypass it.
- NSGs and route tables also apply to private endpoints (`private_endpoint_network_policies = "Enabled"`).
