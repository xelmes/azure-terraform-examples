output "id" {
  description = "Resource ID of the registry."
  value       = azurerm_container_registry.this.id
}

output "name" {
  description = "Name of the registry."
  value       = azurerm_container_registry.this.name
}

output "login_server" {
  description = "Login server, for example myregistry.azurecr.io."
  value       = azurerm_container_registry.this.login_server
}

output "private_endpoint_ip" {
  description = "Private IP of the private endpoint, or null."
  value       = try(azurerm_private_endpoint.this[0].private_service_connection[0].private_ip_address, null)
}
