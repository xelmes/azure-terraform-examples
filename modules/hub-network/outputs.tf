output "vnet_id" {
  description = "ID of the hub VNet."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the hub VNet."
  value       = azurerm_virtual_network.this.name
}

output "subnet_ids" {
  description = "Map of subnet key (firewall, firewall_management, gateway, private_endpoints) to subnet ID."
  value       = { for key, subnet in azurerm_subnet.this : key => subnet.id }
}

output "firewall_id" {
  description = "ID of the Azure Firewall, null when there is none."
  value       = try(azurerm_firewall.this[0].id, null)
}

output "firewall_policy_id" {
  description = "ID of the firewall policy, null when there is none."
  value       = try(azurerm_firewall_policy.this[0].id, null)
}

output "firewall_private_ip" {
  description = "Private IP of the firewall: next hop for spoke routes and DNS server for spokes."
  value       = try(azurerm_firewall.this[0].ip_configuration[0].private_ip_address, null)
}

output "firewall_public_ip" {
  description = "Public IP of the firewall, null when there is none."
  value       = try(azurerm_public_ip.firewall[0].ip_address, null)
}

output "gateway_id" {
  description = "ID of the VPN or ExpressRoute gateway, null when there is none."
  value       = try(azurerm_virtual_network_gateway.this[0].id, null)
}

output "ddos_protection_plan_id" {
  description = "ID of the DDoS protection plan, null when there is none. Spokes can attach to it."
  value       = try(azurerm_network_ddos_protection_plan.this[0].id, null)
}
