data "azurerm_client_config" "current" {}

locals {
  is_prod = var.environment == "prod"

  # Stable per subscription, so globally unique names do not collide between tenants.
  suffix = substr(sha1(data.azurerm_client_config.current.subscription_id), 0, 4)

  hub_subnets = {
    firewall          = cidrsubnet(var.hub_address_space, 4, 0) # /26
    private_endpoints = cidrsubnet(var.hub_address_space, 2, 1) # /24
  }

  spoke_subnets = {
    app               = cidrsubnet(var.spoke_address_space, 2, 0)
    private_endpoints = cidrsubnet(var.spoke_address_space, 2, 1)
    vm                = cidrsubnet(var.spoke_address_space, 2, 2)
  }

  # Azure Firewall always takes the fourth address of its subnet. Known at plan time, so the spoke route table count works on a first apply.
  firewall_private_ip = cidrhost(local.hub_subnets.firewall, 4)

  zones = module.private_dns_zones.ids
}

# ---------- Names ----------

module "naming_hub" {
  source      = "../../modules/naming"
  workload    = "hub"
  environment = var.environment
  location    = var.location
}

module "naming" {
  source      = "../../modules/naming"
  workload    = var.workload
  environment = var.environment
  location    = var.location
  suffix      = local.suffix
}

resource "azurerm_resource_group" "hub" {
  name     = module.naming_hub.names.rg
  location = var.location
  tags     = module.naming_hub.tags
}

resource "azurerm_resource_group" "spoke" {
  name     = module.naming.names.rg
  location = var.location
  tags     = module.naming.tags
}

# ---------- Hub ----------

module "hub" {
  source              = "../../modules/hub-network"
  name                = module.naming_hub.base_name
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  tags                = module.naming_hub.tags
  address_space       = [var.hub_address_space]
  subnet_prefixes     = local.hub_subnets

  firewall = { sku_tier = "Standard" }

  # Outbound traffic is denied by default: only OS updates leave the spoke.
  firewall_rule_collection_groups = {
    "rcg-spokes" = {
      priority = 200
      application_rule_collections = [{
        name     = "allow-os-updates"
        priority = 100
        action   = "Allow"
        rules = [{
          name              = "ubuntu"
          protocols         = [{ type = "Https", port = 443 }, { type = "Http", port = 80 }]
          source_addresses  = [local.spoke_subnets.vm]
          destination_fqdns = ["*.ubuntu.com", "*.canonical.com"]
        }]
      }]
    }
  }

  log_analytics_workspace_id = module.log_analytics.id
}

module "private_dns_zones" {
  source              = "../../modules/private-dns-zones"
  resource_group_name = azurerm_resource_group.hub.name
  tags                = module.naming_hub.tags

  # The spoke resolves through the firewall DNS proxy, so the hub link is enough.
  virtual_network_ids = {
    hub = module.hub.vnet_id
  }
}

module "log_analytics" {
  source              = "../../modules/log-analytics"
  name                = module.naming_hub.names.log
  resource_group_name = azurerm_resource_group.hub.name
  location            = var.location
  tags                = module.naming_hub.tags
  retention_in_days   = local.is_prod ? 90 : 30

  # Creates the Azure Monitor Private Link Scope in the hub.
  private_endpoint = {
    subnet_id = module.hub.subnet_ids["private_endpoints"]
    private_dns_zone_ids = [
      local.zones["privatelink.monitor.azure.com"],
      local.zones["privatelink.oms.opinsights.azure.com"],
      local.zones["privatelink.ods.opinsights.azure.com"],
      local.zones["privatelink.agentsvc.azure-automation.net"],
      local.zones["privatelink.blob.core.windows.net"],
    ]
  }
}

# ---------- Spoke ----------

module "spoke" {
  source              = "../../modules/spoke-network"
  name                = module.naming.base_name
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  tags                = module.naming.tags
  address_space       = [var.spoke_address_space]

  subnets = {
    "snet-app" = {
      address_prefixes = [local.spoke_subnets.app]
      delegation = {
        name         = "app-service"
        service_name = "Microsoft.Web/serverFarms"
      }
    }
    "snet-private-endpoints" = {
      address_prefixes = [local.spoke_subnets.private_endpoints]
      nsg_rules = [{
        name                       = "AllowHttpsFromSpoke"
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        destination_port_range     = "443"
        source_address_prefixes    = [local.spoke_subnets.app, local.spoke_subnets.vm]
        destination_address_prefix = "*"
      }]
    }
    "snet-vm" = {
      address_prefixes = [local.spoke_subnets.vm]
    }
  }

  firewall_private_ip    = local.firewall_private_ip
  use_firewall_dns_proxy = true

  hub_vnet_id             = module.hub.vnet_id
  hub_vnet_name           = module.hub.vnet_name
  hub_resource_group_name = azurerm_resource_group.hub.name

  log_analytics_workspace_id = module.log_analytics.id
}

# ---------- Services ----------

module "key_vault" {
  source              = "../../modules/key-vault"
  name                = module.naming.names.kv
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  tags                = module.naming.tags

  admin_principal_ids = [data.azurerm_client_config.current.object_id]

  private_endpoint = {
    subnet_id            = module.spoke.subnet_ids["snet-private-endpoints"]
    private_dns_zone_ids = [local.zones["privatelink.vaultcore.azure.net"]]
  }

  log_analytics_workspace_id = module.log_analytics.id
}

module "storage" {
  source              = "../../modules/storage-account"
  name                = module.naming.names.st
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  tags                = module.naming.tags

  account_replication_type = local.is_prod ? "ZRS" : "LRS"
  containers               = ["uploads"]

  private_endpoints = {
    blob = {
      subnet_id            = module.spoke.subnet_ids["snet-private-endpoints"]
      private_dns_zone_ids = [local.zones["privatelink.blob.core.windows.net"]]
    }
  }

  log_analytics_workspace_id = module.log_analytics.id
}

module "app_insights" {
  source              = "../../modules/application-insights"
  name                = module.naming.names.appi
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  tags                = module.naming.tags

  log_analytics_workspace_id = module.log_analytics.id
  ampls                      = module.log_analytics.private_link_scope
}

module "app" {
  source              = "../../modules/app-service"
  name                = module.naming.names.app
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  tags                = module.naming.tags

  # Zone redundant in prod only, a single small instance elsewhere.
  sku_name               = local.is_prod ? "P1v3" : "P0v3"
  worker_count           = local.is_prod ? 3 : 1
  zone_balancing_enabled = local.is_prod

  application_stack = { node_version = "20-lts" }
  health_check_path = "/healthz"

  app_settings = {
    KEY_VAULT_URI = module.key_vault.vault_uri
  }
  application_insights_connection_string = module.app_insights.connection_string

  virtual_network_subnet_id = module.spoke.subnet_ids["snet-app"]
  private_endpoint = {
    subnet_id            = module.spoke.subnet_ids["snet-private-endpoints"]
    private_dns_zone_ids = [local.zones["privatelink.azurewebsites.net"]]
  }

  log_analytics_workspace_id = module.log_analytics.id
}

# The app reads its secrets with its own identity.
resource "azurerm_role_assignment" "app_kv_secrets" {
  scope                = module.key_vault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.app.principal_id
}

module "vm" {
  source              = "../../modules/virtual-machine"
  name                = module.naming.names.vm
  resource_group_name = azurerm_resource_group.spoke.name
  location            = var.location
  tags                = module.naming.tags
  os_type             = "Linux"
  subnet_id           = module.spoke.subnet_ids["snet-vm"]

  source_image_reference = {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
  }

  admin_ssh_public_key = var.admin_ssh_public_key

  log_analytics_workspace_id = module.log_analytics.id
}

# ---------- Cost ----------

module "budget" {
  source              = "../../modules/budget-alerts"
  name                = module.naming.names.budget
  resource_group_name = azurerm_resource_group.spoke.name
  tags                = module.naming.tags

  # Built from known values: the module picks the scope type at plan time.
  scope_id   = "/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/${azurerm_resource_group.spoke.name}"
  amount     = var.budget_amount
  start_date = var.budget_start_date

  alert_emails = var.budget_alert_emails
}
