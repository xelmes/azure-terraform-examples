variable "name" {
  description = "Base name of the spoke, used in every resource name (vnet-<name>, rt-<name>, and so on)."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the spoke resources."
  type        = string
}

variable "location" {
  description = "Azure region of the spoke."
  type        = string
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}

variable "address_space" {
  description = "Address space of the spoke VNet."
  type        = list(string)
}

variable "subnets" {
  description = "Subnets of the spoke, keyed by subnet name. Each one gets its own NSG."
  type = map(object({
    address_prefixes                  = list(string)
    service_endpoints                 = optional(list(string), [])
    private_endpoint_network_policies = optional(string, "Enabled")
    default_outbound_access_enabled   = optional(bool, false)
    delegation = optional(object({
      name         = string
      service_name = string # for example Microsoft.Web/serverFarms
      actions      = optional(list(string))
    }))
    nsg_rules = optional(list(object({
      name                         = string
      priority                     = number # 100 to 4095, 4096 is the built-in internet deny
      direction                    = string # Inbound or Outbound
      access                       = string # Allow or Deny
      protocol                     = string # Tcp, Udp, Icmp, Esp, Ah or *
      destination_port_range       = optional(string)
      destination_port_ranges      = optional(list(string))
      source_address_prefix        = optional(string)
      source_address_prefixes      = optional(list(string))
      destination_address_prefix   = optional(string)
      destination_address_prefixes = optional(list(string))
      description                  = optional(string)
    })), [])
  }))

  validation {
    condition = alltrue([
      for s in var.subnets : contains(["Disabled", "Enabled", "NetworkSecurityGroupEnabled", "RouteTableEnabled"], s.private_endpoint_network_policies)
    ])
    error_message = "private_endpoint_network_policies must be Disabled, Enabled, NetworkSecurityGroupEnabled or RouteTableEnabled."
  }

  validation {
    condition = alltrue(flatten([
      for s in var.subnets : [
        for r in s.nsg_rules : r.priority >= 100 && r.priority <= 4095 && contains(["Inbound", "Outbound"], r.direction) && contains(["Allow", "Deny"], r.access)
      ]
    ]))
    error_message = "NSG rules need a priority from 100 to 4095, direction Inbound or Outbound and access Allow or Deny."
  }
}

variable "firewall_private_ip" {
  description = "Private IP of the hub firewall. Used by route_to_firewall and use_firewall_dns_proxy."
  type        = string
  default     = null
}

variable "route_to_firewall" {
  description = "Create a route table that sends 0.0.0.0/0 from every subnet to the hub firewall. Needs firewall_private_ip."
  type        = bool
  default     = false
}

variable "use_firewall_dns_proxy" {
  description = "Use the hub firewall (DNS proxy) as DNS server of the VNet. Needs firewall_private_ip."
  type        = bool
  default     = false
}

variable "hub_vnet_id" {
  description = "ID of the hub VNet to peer with."
  type        = string
}

variable "hub_vnet_name" {
  description = "Name of the hub VNet, for the hub to spoke peering."
  type        = string
}

variable "hub_resource_group_name" {
  description = "Resource group of the hub VNet, for the hub to spoke peering."
  type        = string
}

variable "use_remote_gateways" {
  description = "Use the VPN or ExpressRoute gateway of the hub. The hub must have a gateway."
  type        = bool
  default     = false
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace for VNet and NSG diagnostics. Null disables diagnostics."
  type        = string
  default     = null
}
