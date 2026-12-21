variable "name" {
  description = "Base name of the hub, used in every resource name (vnet-<name>, afw-<name>, and so on)."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the hub resources."
  type        = string
}

variable "location" {
  description = "Azure region of the hub."
  type        = string
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}

variable "address_space" {
  description = "Address space of the hub VNet."
  type        = list(string)
}

variable "subnet_prefixes" {
  description = "Address prefix of each hub subnet. Leave a value null to skip that subnet."
  type = object({
    firewall            = optional(string) # AzureFirewallSubnet, /26 minimum
    firewall_management = optional(string) # AzureFirewallManagementSubnet, /26 minimum
    gateway             = optional(string) # GatewaySubnet, /27 or larger
    private_endpoints   = optional(string)
  })
}

variable "private_endpoint_subnet_name" {
  description = "Name of the private endpoint subnet."
  type        = string
  default     = "snet-private-endpoints"
}

variable "firewall" {
  description = "Azure Firewall settings. Null means no firewall."
  type = object({
    sku_tier                 = optional(string, "Standard")
    zones                    = optional(list(string), ["1", "2", "3"])
    threat_intel_mode        = optional(string, "Deny")
    dns_servers              = optional(list(string))   # null uses Azure DNS
    intrusion_detection_mode = optional(string, "Deny") # Premium only
  })
  default = null

  validation {
    condition     = var.firewall == null || contains(["Basic", "Standard", "Premium"], try(var.firewall.sku_tier, ""))
    error_message = "firewall.sku_tier must be Basic, Standard or Premium."
  }

  validation {
    condition     = var.firewall == null || contains(["Off", "Alert", "Deny"], try(var.firewall.threat_intel_mode, ""))
    error_message = "firewall.threat_intel_mode must be Off, Alert or Deny."
  }

  validation {
    condition     = var.firewall == null || contains(["Off", "Alert", "Deny"], try(var.firewall.intrusion_detection_mode, ""))
    error_message = "firewall.intrusion_detection_mode must be Off, Alert or Deny."
  }
}

variable "firewall_rule_collection_groups" {
  description = "Firewall policy rule collection groups, keyed by group name."
  type = map(object({
    priority = number
    network_rule_collections = optional(list(object({
      name     = string
      priority = number
      action   = string # Allow or Deny
      rules = list(object({
        name                  = string
        protocols             = list(string) # TCP, UDP, ICMP, Any
        source_addresses      = optional(list(string))
        source_ip_groups      = optional(list(string))
        destination_addresses = optional(list(string))
        destination_ip_groups = optional(list(string))
        destination_fqdns     = optional(list(string))
        destination_ports     = list(string)
      }))
    })), [])
    application_rule_collections = optional(list(object({
      name     = string
      priority = number
      action   = string # Allow or Deny
      rules = list(object({
        name = string
        protocols = list(object({
          type = string # Http or Https
          port = number
        }))
        source_addresses      = optional(list(string))
        source_ip_groups      = optional(list(string))
        destination_fqdns     = optional(list(string))
        destination_fqdn_tags = optional(list(string))
      }))
    })), [])
    nat_rule_collections = optional(list(object({
      name     = string
      priority = number
      rules = list(object({
        name                = string
        protocols           = list(string) # TCP or UDP
        source_addresses    = list(string)
        destination_address = optional(string) # null uses the firewall public IP
        destination_ports   = list(string)
        translated_address  = string
        translated_port     = number
      }))
    })), [])
  }))
  default = {}

  validation {
    condition = alltrue(flatten([
      for g in var.firewall_rule_collection_groups : [
        [for c in g.network_rule_collections : contains(["Allow", "Deny"], c.action)],
        [for c in g.application_rule_collections : contains(["Allow", "Deny"], c.action)]
      ]
    ]))
    error_message = "Rule collection action must be Allow or Deny."
  }
}

variable "gateway" {
  description = "VPN or ExpressRoute gateway settings. Null means no gateway."
  type = object({
    type          = optional(string, "Vpn") # Vpn or ExpressRoute
    sku           = optional(string, "VpnGw1AZ")
    active_active = optional(bool, false) # VPN only, needs a second public IP
    bgp_enabled   = optional(bool, false)
    zones         = optional(list(string), ["1", "2", "3"])
  })
  default = null

  validation {
    condition     = var.gateway == null || contains(["Vpn", "ExpressRoute"], try(var.gateway.type, ""))
    error_message = "gateway.type must be Vpn or ExpressRoute."
  }
}

variable "ddos_protection_plan_enabled" {
  description = "Create a DDoS Network Protection plan and attach it to the hub VNet."
  type        = bool
  default     = false
}

variable "flow_logs" {
  description = "VNet flow logs settings. Null means no flow logs."
  type = object({
    network_watcher_name                = string # usually NetworkWatcher_<region>
    network_watcher_resource_group_name = string # usually NetworkWatcherRG
    storage_account_id                  = string
    retention_days                      = optional(number, 30)
    traffic_analytics = optional(object({
      workspace_id        = string # workspace GUID (customer ID)
      workspace_region    = string
      interval_in_minutes = optional(number, 10)
    }))
  })
  default = null
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace for diagnostics and traffic analytics. Null disables diagnostics."
  type        = string
  default     = null
}
