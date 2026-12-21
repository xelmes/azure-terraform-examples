output "id" {
  description = "Resource ID of the SQL server."
  value       = azurerm_mssql_server.this.id
}

output "name" {
  description = "Name of the SQL server."
  value       = azurerm_mssql_server.this.name
}

output "fqdn" {
  description = "Server FQDN. Resolves to the private IP from networks linked to the private DNS zone."
  value       = azurerm_mssql_server.this.fully_qualified_domain_name
}

output "principal_id" {
  description = "Object ID of the server managed identity."
  value       = azurerm_mssql_server.this.identity[0].principal_id
}

output "database_ids" {
  description = "Resource IDs of the databases, by name."
  value       = { for k, db in azurerm_mssql_database.this : k => db.id }
}

output "private_endpoint_ip" {
  description = "Private IP of the private endpoint, or null."
  value       = try(azurerm_private_endpoint.this[0].private_service_connection[0].private_ip_address, null)
}
