# hub-network

Hub VNet of a hub and spoke topology: the shared subnets, an optional Azure Firewall with its policy, an optional VPN or ExpressRoute gateway, an optional DDoS protection plan, optional VNet flow logs and diagnostics sent to Log Analytics.

## Usage

```hcl
module "hub" {
  source = "../../modules/hub-network"

  name                = "hub-weu"
  resource_group_name = "rg-hub-network"
  location            = "westeurope"
  address_space       = ["10.0.0.0/22"]

  subnet_prefixes = {
    firewall          = "10.0.0.0/26"
    gateway           = "10.0.0.64/27"
    private_endpoints = "10.0.1.0/24"
  }

  firewall = {
    sku_tier = "Standard"
  }

  firewall_rule_collection_groups = {
    "rcg-spokes" = {
      priority = 200
      application_rule_collections = [{
        name     = "allow-updates"
        priority = 100
        action   = "Allow"
        rules = [{
          name                  = "windows-update"
          protocols             = [{ type = "Https", port = 443 }]
          source_addresses      = ["10.1.0.0/16"]
          destination_fqdn_tags = ["WindowsUpdate"]
        }]
      }]
    }
  }

  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id
}
```

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `address_space` | Address space of the hub VNet. | required |
| `subnet_prefixes` | Prefixes of `firewall`, `firewall_management`, `gateway` and `private_endpoints`. A null value skips the subnet. | required |
| `firewall` | `sku_tier` (Basic, Standard, Premium), `zones`, `threat_intel_mode`, `dns_servers`, `intrusion_detection_mode` (Premium). Null means no firewall. | `null` |
| `firewall_rule_collection_groups` | Network, application and DNAT rule collections of the policy. | `{}` |
| `gateway` | `type` (Vpn, ExpressRoute), `sku`, `active_active`, `bgp_enabled`, `zones`. Null means no gateway. | `null` |
| `ddos_protection_plan_enabled` | Create and attach a DDoS Network Protection plan. | `false` |
| `flow_logs` | Network Watcher, storage account, retention and optional traffic analytics for VNet flow logs. | `null` |
| `log_analytics_workspace_id` | Workspace for diagnostics (all logs and metrics). | `null` |

Outputs: `vnet_id`, `vnet_name`, `subnet_ids`, `firewall_id`, `firewall_policy_id`, `firewall_private_ip`, `firewall_public_ip`, `gateway_id`, `ddos_protection_plan_id`.

The Basic firewall tier needs `subnet_prefixes.firewall_management` and does not support DNS proxy.

## Security by default

- Azure Firewall denies all traffic until a rule collection allows it.
- Threat intelligence is in `Deny` mode, and IDPS is in `Deny` mode on the Premium tier.
- DNS proxy is on (Standard and Premium), so spokes can use the firewall as DNS server and FQDN rules match what clients resolve.
- Firewall, gateway and public IPs are zone redundant by default.
- The private endpoint subnet applies NSGs and route tables to endpoints and has no default outbound internet access.
- Firewall logs use resource-specific tables in Log Analytics.
