output "id" {
  description = "Resource ID of the workspace."
  value       = azurerm_log_analytics_workspace.this.id
}

output "name" {
  description = "Name of the workspace."
  value       = azurerm_log_analytics_workspace.this.name
}

output "workspace_id" {
  description = "Workspace (customer) ID used by agents and queries."
  value       = azurerm_log_analytics_workspace.this.workspace_id
}

output "private_link_scope_id" {
  description = "Resource ID of the Azure Monitor Private Link Scope, or null."
  value       = try(azurerm_monitor_private_link_scope.this[0].id, null)
}

output "private_link_scope" {
  description = "Name and resource group of the private link scope, or null. Pass it to other modules as ampls."
  value       = var.private_endpoint == null ? null : local.ampls

  # Callers wait for the scope to exist before they link to it.
  depends_on = [azurerm_monitor_private_link_scope.this]
}

output "private_endpoint_ip" {
  description = "First private IP of the private endpoint, or null."
  value       = try(azurerm_private_endpoint.this[0].private_service_connection[0].private_ip_address, null)
}
