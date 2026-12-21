locals {
  # Azure requires these exact names for the firewall and gateway subnets.
  subnet_names = {
    firewall            = "AzureFirewallSubnet"
    firewall_management = "AzureFirewallManagementSubnet"
    gateway             = "GatewaySubnet"
    private_endpoints   = var.private_endpoint_subnet_name
  }

  subnets = { for key, prefix in var.subnet_prefixes : key => prefix if prefix != null }

  firewall_enabled   = var.firewall != null
  firewall_mgmt      = local.firewall_enabled && var.subnet_prefixes.firewall_management != null
  gateway_enabled    = var.gateway != null
  gateway_ip_configs = local.gateway_enabled ? (var.gateway.active_active ? ["primary", "secondary"] : ["primary"]) : []

  diagnostic_targets = merge(
    { vnet = azurerm_virtual_network.this.id },
    local.firewall_enabled ? {
      firewall = azurerm_firewall.this[0].id
      pip-fw   = azurerm_public_ip.firewall[0].id
    } : {},
    local.gateway_enabled ? merge(
      { gateway = azurerm_virtual_network_gateway.this[0].id },
      { for k in local.gateway_ip_configs : "pip-gw-${k}" => azurerm_public_ip.gateway[k].id }
    ) : {}
  )
}

# DDoS Network Protection: optional because the plan has a high fixed monthly cost.
resource "azurerm_network_ddos_protection_plan" "this" {
  count = var.ddos_protection_plan_enabled ? 1 : 0

  name                = "ddos-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_virtual_network" "this" {
  name                = "vnet-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  tags                = var.tags

  dynamic "ddos_protection_plan" {
    for_each = var.ddos_protection_plan_enabled ? [1] : []

    content {
      id     = azurerm_network_ddos_protection_plan.this[0].id
      enable = true
    }
  }
}

resource "azurerm_subnet" "this" {
  for_each = local.subnets

  name                 = local.subnet_names[each.key]
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = [each.value]

  # NSGs and route tables also apply to private endpoints; no implicit internet egress there.
  private_endpoint_network_policies = each.key == "private_endpoints" ? "Enabled" : "Disabled"
  default_outbound_access_enabled   = each.key != "private_endpoints"
}

# ---------- Azure Firewall ----------

resource "azurerm_public_ip" "firewall" {
  count = local.firewall_enabled ? 1 : 0

  name                = "pip-fw-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.firewall.zones
  tags                = var.tags
}

resource "azurerm_public_ip" "firewall_management" {
  count = local.firewall_mgmt ? 1 : 0

  name                = "pip-fw-mgmt-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.firewall.zones
  tags                = var.tags
}

resource "azurerm_firewall_policy" "this" {
  count = local.firewall_enabled ? 1 : 0

  name                     = "afwp-${var.name}"
  location                 = var.location
  resource_group_name      = var.resource_group_name
  sku                      = var.firewall.sku_tier
  threat_intelligence_mode = var.firewall.threat_intel_mode
  tags                     = var.tags

  # DNS proxy lets spokes use the firewall as DNS server, so FQDN rules and private DNS zones work together.
  # The Basic tier does not support DNS proxy.
  dynamic "dns" {
    for_each = var.firewall.sku_tier == "Basic" ? [] : [1]

    content {
      proxy_enabled = true
      servers       = var.firewall.dns_servers
    }
  }

  dynamic "intrusion_detection" {
    for_each = var.firewall.sku_tier == "Premium" ? [1] : []

    content {
      mode = var.firewall.intrusion_detection_mode
    }
  }
}

resource "azurerm_firewall" "this" {
  count = local.firewall_enabled ? 1 : 0

  name                = "afw-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = var.firewall.sku_tier
  firewall_policy_id  = azurerm_firewall_policy.this[0].id
  zones               = var.firewall.zones
  tags                = var.tags

  ip_configuration {
    name                 = "ipconfig"
    subnet_id            = azurerm_subnet.this["firewall"].id
    public_ip_address_id = azurerm_public_ip.firewall[0].id
  }

  # Separate management traffic: required by the Basic tier and for forced tunneling.
  dynamic "management_ip_configuration" {
    for_each = local.firewall_mgmt ? [1] : []

    content {
      name                 = "mgmt"
      subnet_id            = azurerm_subnet.this["firewall_management"].id
      public_ip_address_id = azurerm_public_ip.firewall_management[0].id
    }
  }

  lifecycle {
    precondition {
      condition     = var.subnet_prefixes.firewall != null
      error_message = "subnet_prefixes.firewall is required when firewall is set."
    }
    precondition {
      condition     = var.firewall.sku_tier != "Basic" || var.subnet_prefixes.firewall_management != null
      error_message = "The Basic firewall tier needs subnet_prefixes.firewall_management."
    }
  }
}

# Firewall denies everything by default: only these collections open traffic.
resource "azurerm_firewall_policy_rule_collection_group" "this" {
  for_each = local.firewall_enabled ? var.firewall_rule_collection_groups : {}

  name               = each.key
  firewall_policy_id = azurerm_firewall_policy.this[0].id
  priority           = each.value.priority

  dynamic "network_rule_collection" {
    for_each = each.value.network_rule_collections

    content {
      name     = network_rule_collection.value.name
      priority = network_rule_collection.value.priority
      action   = network_rule_collection.value.action

      dynamic "rule" {
        for_each = network_rule_collection.value.rules

        content {
          name                  = rule.value.name
          protocols             = rule.value.protocols
          source_addresses      = rule.value.source_addresses
          source_ip_groups      = rule.value.source_ip_groups
          destination_addresses = rule.value.destination_addresses
          destination_ip_groups = rule.value.destination_ip_groups
          destination_fqdns     = rule.value.destination_fqdns
          destination_ports     = rule.value.destination_ports
        }
      }
    }
  }

  dynamic "application_rule_collection" {
    for_each = each.value.application_rule_collections

    content {
      name     = application_rule_collection.value.name
      priority = application_rule_collection.value.priority
      action   = application_rule_collection.value.action

      dynamic "rule" {
        for_each = application_rule_collection.value.rules

        content {
          name                  = rule.value.name
          source_addresses      = rule.value.source_addresses
          source_ip_groups      = rule.value.source_ip_groups
          destination_fqdns     = rule.value.destination_fqdns
          destination_fqdn_tags = rule.value.destination_fqdn_tags

          dynamic "protocols" {
            for_each = rule.value.protocols

            content {
              type = protocols.value.type
              port = protocols.value.port
            }
          }
        }
      }
    }
  }

  dynamic "nat_rule_collection" {
    for_each = each.value.nat_rule_collections

    content {
      name     = nat_rule_collection.value.name
      priority = nat_rule_collection.value.priority
      action   = "Dnat"

      dynamic "rule" {
        for_each = nat_rule_collection.value.rules

        content {
          name             = rule.value.name
          protocols        = rule.value.protocols
          source_addresses = rule.value.source_addresses
          # Defaults to the firewall public IP, which is only known after apply.
          destination_address = coalesce(rule.value.destination_address, azurerm_public_ip.firewall[0].ip_address)
          destination_ports   = rule.value.destination_ports
          translated_address  = rule.value.translated_address
          translated_port     = rule.value.translated_port
        }
      }
    }
  }
}

# ---------- VPN or ExpressRoute gateway ----------

resource "azurerm_public_ip" "gateway" {
  for_each = toset(local.gateway_ip_configs)

  name                = "pip-gw-${var.name}-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.gateway.zones
  tags                = var.tags
}

resource "azurerm_virtual_network_gateway" "this" {
  count = local.gateway_enabled ? 1 : 0

  name                = "vgw-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  type                = var.gateway.type
  vpn_type            = var.gateway.type == "Vpn" ? "RouteBased" : null
  sku                 = var.gateway.sku
  active_active       = var.gateway.type == "Vpn" ? var.gateway.active_active : false
  bgp_enabled         = var.gateway.bgp_enabled
  tags                = var.tags

  dynamic "ip_configuration" {
    for_each = local.gateway_ip_configs

    content {
      name                          = ip_configuration.value
      subnet_id                     = azurerm_subnet.this["gateway"].id
      public_ip_address_id          = azurerm_public_ip.gateway[ip_configuration.value].id
      private_ip_address_allocation = "Dynamic"
    }
  }

  lifecycle {
    precondition {
      condition     = var.subnet_prefixes.gateway != null
      error_message = "subnet_prefixes.gateway is required when gateway is set."
    }
    precondition {
      condition     = var.gateway.type == "Vpn" || !var.gateway.active_active
      error_message = "active_active only applies to VPN gateways."
    }
  }
}

# ---------- VNet flow logs ----------

resource "azurerm_network_watcher_flow_log" "this" {
  count = var.flow_logs == null ? 0 : 1

  name                 = "fl-vnet-${var.name}"
  location             = var.location
  network_watcher_name = var.flow_logs.network_watcher_name
  resource_group_name  = var.flow_logs.network_watcher_resource_group_name
  target_resource_id   = azurerm_virtual_network.this.id
  storage_account_id   = var.flow_logs.storage_account_id
  enabled              = true
  version              = 2
  tags                 = var.tags

  retention_policy {
    enabled = true
    days    = var.flow_logs.retention_days
  }

  dynamic "traffic_analytics" {
    for_each = var.flow_logs.traffic_analytics == null ? [] : [var.flow_logs.traffic_analytics]

    content {
      enabled               = true
      workspace_id          = traffic_analytics.value.workspace_id
      workspace_region      = traffic_analytics.value.workspace_region
      workspace_resource_id = var.log_analytics_workspace_id
      interval_in_minutes   = traffic_analytics.value.interval_in_minutes
    }
  }

  lifecycle {
    precondition {
      condition     = var.flow_logs.traffic_analytics == null || var.log_analytics_workspace_id != null
      error_message = "Traffic analytics needs log_analytics_workspace_id."
    }
  }
}

# ---------- Diagnostics ----------

resource "azurerm_monitor_diagnostic_setting" "this" {
  for_each = var.log_analytics_workspace_id == null ? {} : local.diagnostic_targets

  name                       = "diag-${each.key}"
  target_resource_id         = each.value
  log_analytics_workspace_id = var.log_analytics_workspace_id
  # Resource-specific tables are the recommended format for Azure Firewall logs.
  log_analytics_destination_type = each.key == "firewall" ? "Dedicated" : null

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
