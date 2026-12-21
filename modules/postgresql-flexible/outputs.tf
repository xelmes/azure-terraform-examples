output "id" {
  description = "Resource ID of the server."
  value       = azurerm_postgresql_flexible_server.this.id
}

output "name" {
  description = "Name of the server."
  value       = azurerm_postgresql_flexible_server.this.name
}

output "fqdn" {
  description = "Server FQDN. Resolves to the private IP from networks linked to the private DNS zone."
  value       = azurerm_postgresql_flexible_server.this.fqdn
}

output "private_endpoint_ip" {
  description = "Private IP of the private endpoint, or null."
  value       = try(azurerm_private_endpoint.this[0].private_service_connection[0].private_ip_address, null)
}
