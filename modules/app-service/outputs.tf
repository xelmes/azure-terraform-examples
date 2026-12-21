output "id" {
  description = "Resource ID of the web app."
  value       = azurerm_linux_web_app.this.id
}

output "name" {
  description = "Name of the web app."
  value       = azurerm_linux_web_app.this.name
}

output "default_hostname" {
  description = "Default host name. Resolves to the private IP from networks linked to the private DNS zone."
  value       = azurerm_linux_web_app.this.default_hostname
}

output "principal_id" {
  description = "Object ID of the system assigned identity, for role assignments (AcrPull, Key Vault Secrets User...)."
  value       = azurerm_linux_web_app.this.identity[0].principal_id
}

output "service_plan_id" {
  description = "ID of the App Service plan used by the app (created or passed in)."
  value       = local.service_plan_id
}

output "slot_principal_ids" {
  description = "Object IDs of the slot system assigned identities, by slot name."
  value       = { for k, s in azurerm_linux_web_app_slot.this : k => s.identity[0].principal_id }
}

output "private_endpoint_ip" {
  description = "Private IP of the private endpoint, or null."
  value       = try(azurerm_private_endpoint.this[0].private_service_connection[0].private_ip_address, null)
}
