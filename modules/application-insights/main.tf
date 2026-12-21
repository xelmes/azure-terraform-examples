# Workspace-based: the telemetry is stored in the given Log Analytics workspace.
resource "azurerm_application_insights" "this" {
  name                         = var.name
  resource_group_name          = var.resource_group_name
  location                     = var.location
  workspace_id                 = var.log_analytics_workspace_id
  application_type             = var.application_type
  retention_in_days            = var.retention_in_days
  daily_data_cap_in_gb         = var.daily_data_cap_in_gb
  sampling_percentage          = var.sampling_percentage
  local_authentication_enabled = !var.local_authentication_disabled
  internet_ingestion_enabled   = var.internet_ingestion_enabled
  internet_query_enabled       = var.internet_query_enabled
  tags                         = var.tags
}

# Linking to the hub AMPLS lets apps send telemetry over private IPs.
resource "azurerm_monitor_private_link_scoped_service" "this" {
  count = var.ampls == null ? 0 : 1

  name                = "amplsservice-${var.name}"
  resource_group_name = var.ampls.resource_group_name
  scope_name          = var.ampls.name
  linked_resource_id  = azurerm_application_insights.this.id
}
