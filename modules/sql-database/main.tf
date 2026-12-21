# Entra ID authentication only: no SQL admin password to store or leak.
resource "azurerm_mssql_server" "this" {
  name                          = var.name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  version                       = "12.0"
  minimum_tls_version           = var.minimum_tls_version
  public_network_access_enabled = var.public_network_access_enabled
  tags                          = var.tags

  azuread_administrator {
    login_username              = var.entra_admin.login_username
    object_id                   = var.entra_admin.object_id
    azuread_authentication_only = true
  }

  identity {
    type = "SystemAssigned"
  }
}

resource "azurerm_mssql_database" "this" {
  for_each             = var.databases
  name                 = each.key
  server_id            = azurerm_mssql_server.this.id
  sku_name             = each.value.sku_name
  max_size_gb          = each.value.max_size_gb
  zone_redundant       = each.value.zone_redundant
  storage_account_type = each.value.backup_storage_redundancy
  tags                 = var.tags

  short_term_retention_policy {
    retention_days           = each.value.short_term_retention_days
    backup_interval_in_hours = each.value.backup_interval_in_hours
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
    private_connection_resource_id = azurerm_mssql_server.this.id
    subresource_names              = ["sqlServer"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = var.private_endpoint.private_dns_zone_ids
  }
}

# Server audit goes to Log Analytics through the master database diagnostics.
resource "azurerm_monitor_diagnostic_setting" "audit" {
  count                      = var.log_analytics_workspace_id == null ? 0 : 1
  name                       = "diag-${var.name}-audit"
  target_resource_id         = "${azurerm_mssql_server.this.id}/databases/master"
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category = "SQLSecurityAuditEvents"
  }
}

resource "azurerm_mssql_server_extended_auditing_policy" "this" {
  count                  = var.log_analytics_workspace_id == null ? 0 : 1
  server_id              = azurerm_mssql_server.this.id
  log_monitoring_enabled = true

  depends_on = [azurerm_monitor_diagnostic_setting.audit]
}

resource "azurerm_monitor_diagnostic_setting" "database" {
  for_each                   = var.log_analytics_workspace_id == null ? {} : var.databases
  name                       = "diag-${each.key}"
  target_resource_id         = azurerm_mssql_database.this[each.key].id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
