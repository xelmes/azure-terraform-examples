# Local auth is off: agents and users sign in with Entra ID, not shared keys.
resource "azurerm_log_analytics_workspace" "this" {
  name                         = var.name
  resource_group_name          = var.resource_group_name
  location                     = var.location
  sku                          = var.sku
  retention_in_days            = var.retention_in_days
  daily_quota_gb               = var.daily_quota_gb
  local_authentication_enabled = false
  internet_ingestion_enabled   = var.internet_ingestion_enabled
  internet_query_enabled       = var.internet_query_enabled
  tags                         = var.tags
}

# The private link scope lets the hub reach Azure Monitor over private IPs.
resource "azurerm_monitor_private_link_scope" "this" {
  count = var.private_endpoint == null ? 0 : 1

  name                  = local.ampls.name
  resource_group_name   = var.resource_group_name
  ingestion_access_mode = var.ampls_ingestion_access_mode
  query_access_mode     = var.ampls_query_access_mode
  tags                  = var.tags
}

locals {
  # The workspace joins the new scope, or an existing one given by var.ampls.
  ampls = var.private_endpoint != null ? {
    name                = "ampls-${var.name}"
    resource_group_name = var.resource_group_name
  } : var.ampls
}

resource "azurerm_monitor_private_link_scoped_service" "this" {
  count = local.ampls == null ? 0 : 1

  name                = "amplsservice-${var.name}"
  resource_group_name = local.ampls.resource_group_name
  scope_name          = local.ampls.name
  linked_resource_id  = azurerm_log_analytics_workspace.this.id

  depends_on = [azurerm_monitor_private_link_scope.this]
}

# One endpoint for the scope. It needs the monitor, oms, ods, agentsvc and blob zones.
resource "azurerm_private_endpoint" "this" {
  count = var.private_endpoint == null ? 0 : 1

  name                = "pe-${var.name}"
  resource_group_name = var.resource_group_name
  location            = var.location
  subnet_id           = var.private_endpoint.subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-${var.name}"
    private_connection_resource_id = azurerm_monitor_private_link_scope.this[0].id
    subresource_names              = ["azuremonitor"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = var.private_endpoint.private_dns_zone_ids
  }

  # The scope must hold the workspace before the endpoint publishes its DNS records.
  depends_on = [azurerm_monitor_private_link_scoped_service.this]
}
