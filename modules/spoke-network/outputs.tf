output "vnet_id" {
  description = "ID of the spoke VNet."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the spoke VNet."
  value       = azurerm_virtual_network.this.name
}

output "subnet_ids" {
  description = "Map of subnet name to subnet ID."
  value       = { for key, subnet in azurerm_subnet.this : key => subnet.id }
}

output "nsg_ids" {
  description = "Map of subnet name to NSG ID."
  value       = { for key, nsg in azurerm_network_security_group.this : key => nsg.id }
}

output "route_table_id" {
  description = "ID of the route table, null when there is none."
  value       = try(azurerm_route_table.this[0].id, null)
}
