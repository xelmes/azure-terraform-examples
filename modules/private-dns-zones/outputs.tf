output "ids" {
  description = "Map of zone name to zone ID."
  value       = { for name, zone in azurerm_private_dns_zone.this : name => zone.id }
}
