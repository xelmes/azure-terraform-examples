locals {
  service_plan_id = var.service_plan_id == null ? azurerm_service_plan.this[0].id : var.service_plan_id
  identity_type   = length(var.user_assigned_identity_ids) == 0 ? "SystemAssigned" : "SystemAssigned, UserAssigned"

  app_settings = merge(
    var.application_insights_connection_string == null ? {} : {
      APPLICATIONINSIGHTS_CONNECTION_STRING      = var.application_insights_connection_string
      ApplicationInsightsAgent_EXTENSION_VERSION = "~3"
    },
    var.app_settings,
  )
}

resource "azurerm_service_plan" "this" {
  count                  = var.service_plan_id == null ? 1 : 0
  name                   = "asp-${var.name}"
  resource_group_name    = var.resource_group_name
  location               = var.location
  os_type                = "Linux"
  sku_name               = var.sku_name
  worker_count           = var.worker_count
  zone_balancing_enabled = var.zone_balancing_enabled
  tags                   = var.tags

  lifecycle {
    precondition {
      condition     = !var.zone_balancing_enabled || var.worker_count >= 2
      error_message = "Zone balancing needs worker_count >= 2."
    }
  }
}

# HTTPS only, TLS 1.2, no FTP or basic auth publishing, public access off by default.
resource "azurerm_linux_web_app" "this" {
  name                                           = var.name
  resource_group_name                            = var.resource_group_name
  location                                       = var.location
  service_plan_id                                = local.service_plan_id
  https_only                                     = true
  public_network_access_enabled                  = var.public_network_access_enabled
  virtual_network_subnet_id                      = var.virtual_network_subnet_id
  vnet_image_pull_enabled                        = var.virtual_network_subnet_id != null
  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false
  client_affinity_enabled                        = false
  app_settings                                   = local.app_settings
  tags                                           = var.tags

  identity {
    type         = local.identity_type
    identity_ids = var.user_assigned_identity_ids
  }

  site_config {
    always_on                               = var.always_on
    ftps_state                              = "Disabled"
    minimum_tls_version                     = "1.2"
    scm_minimum_tls_version                 = "1.2"
    http2_enabled                           = true
    vnet_route_all_enabled                  = var.virtual_network_subnet_id != null && var.vnet_route_all_enabled
    health_check_path                       = var.health_check_path
    health_check_eviction_time_in_min       = var.health_check_path == null ? null : var.health_check_eviction_time_in_min
    container_registry_use_managed_identity = var.container_registry_use_managed_identity

    dynamic "application_stack" {
      for_each = var.application_stack == null ? [] : [var.application_stack]
      content {
        docker_image_name   = application_stack.value.docker_image_name
        docker_registry_url = application_stack.value.docker_registry_url
        dotnet_version      = application_stack.value.dotnet_version
        java_server         = application_stack.value.java_server
        java_server_version = application_stack.value.java_server_version
        java_version        = application_stack.value.java_version
        node_version        = application_stack.value.node_version
        php_version         = application_stack.value.php_version
        python_version      = application_stack.value.python_version
      }
    }
  }

  dynamic "connection_string" {
    for_each = var.connection_strings
    content {
      name  = connection_string.key
      type  = connection_string.value.type
      value = connection_string.value.value
    }
  }
}

# Slots get the same hardening as the production app.
resource "azurerm_linux_web_app_slot" "this" {
  for_each                                       = var.slots
  name                                           = each.key
  app_service_id                                 = azurerm_linux_web_app.this.id
  https_only                                     = true
  public_network_access_enabled                  = var.public_network_access_enabled
  virtual_network_subnet_id                      = var.virtual_network_subnet_id
  vnet_image_pull_enabled                        = var.virtual_network_subnet_id != null
  ftp_publish_basic_authentication_enabled       = false
  webdeploy_publish_basic_authentication_enabled = false
  client_affinity_enabled                        = false
  app_settings                                   = merge(local.app_settings, each.value.app_settings)
  tags                                           = var.tags

  identity {
    type         = local.identity_type
    identity_ids = var.user_assigned_identity_ids
  }

  site_config {
    always_on                               = var.always_on
    ftps_state                              = "Disabled"
    minimum_tls_version                     = "1.2"
    scm_minimum_tls_version                 = "1.2"
    http2_enabled                           = true
    vnet_route_all_enabled                  = var.virtual_network_subnet_id != null && var.vnet_route_all_enabled
    health_check_path                       = var.health_check_path
    health_check_eviction_time_in_min       = var.health_check_path == null ? null : var.health_check_eviction_time_in_min
    container_registry_use_managed_identity = var.container_registry_use_managed_identity

    dynamic "application_stack" {
      for_each = var.application_stack == null ? [] : [var.application_stack]
      content {
        docker_image_name   = application_stack.value.docker_image_name
        docker_registry_url = application_stack.value.docker_registry_url
        dotnet_version      = application_stack.value.dotnet_version
        java_server         = application_stack.value.java_server
        java_server_version = application_stack.value.java_server_version
        java_version        = application_stack.value.java_version
        node_version        = application_stack.value.node_version
        php_version         = application_stack.value.php_version
        python_version      = application_stack.value.python_version
      }
    }
  }

  dynamic "connection_string" {
    for_each = var.connection_strings
    content {
      name  = connection_string.key
      type  = connection_string.value.type
      value = connection_string.value.value
    }
  }
}

resource "azurerm_private_endpoint" "this" {
  count               = var.private_endpoint == null ? 0 : 1
  name                = "pe-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint.subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-${var.name}"
    private_connection_resource_id = azurerm_linux_web_app.this.id
    subresource_names              = ["sites"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = var.private_endpoint.private_dns_zone_ids
  }
}

resource "azurerm_monitor_diagnostic_setting" "this" {
  count                      = var.log_analytics_workspace_id == null ? 0 : 1
  name                       = "diag-${var.name}"
  target_resource_id         = azurerm_linux_web_app.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# With public access off, each slot needs its own private endpoint to be reachable.
resource "azurerm_private_endpoint" "slot" {
  for_each            = var.private_endpoint == null ? {} : var.slots
  name                = "pe-${var.name}-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint.subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-${var.name}-${each.key}"
    private_connection_resource_id = azurerm_linux_web_app.this.id
    subresource_names              = ["sites-${each.key}"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = var.private_endpoint.private_dns_zone_ids
  }

  depends_on = [azurerm_linux_web_app_slot.this]
}
