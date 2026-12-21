output "id" {
  description = "Resource ID of Application Insights."
  value       = azurerm_application_insights.this.id
}

output "name" {
  description = "Name of Application Insights."
  value       = azurerm_application_insights.this.name
}

output "app_id" {
  description = "Application ID used by the query API."
  value       = azurerm_application_insights.this.app_id
}

output "connection_string" {
  description = "Connection string for the SDKs and agents."
  value       = azurerm_application_insights.this.connection_string
  sensitive   = true
}
