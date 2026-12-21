output "key_vault_id" {
  description = "Resource ID of the Key Vault."
  value       = azurerm_key_vault.this.id
}

output "key_vault_uri" {
  description = "Vault URI, resolved to the private endpoint from inside the VNet."
  value       = azurerm_key_vault.this.vault_uri
}

output "private_endpoint_ip" {
  description = "Private IP address of the Key Vault private endpoint."
  value       = azurerm_private_endpoint.key_vault.private_service_connection[0].private_ip_address
}

output "virtual_network_id" {
  description = "Resource ID of the virtual network linked to the private DNS zone."
  value       = azurerm_virtual_network.this.id
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace that receives the diagnostics."
  value       = azurerm_log_analytics_workspace.this.id
}
