output "id" {
  description = "ID of the VM."
  value       = local.vm_id
}

output "name" {
  description = "Name of the VM."
  value       = var.name
}

output "private_ip_address" {
  description = "Private IP of the VM."
  value       = azurerm_network_interface.this.private_ip_address
}

output "principal_id" {
  description = "Object ID of the system-assigned managed identity."
  value       = local.is_linux ? azurerm_linux_virtual_machine.this[0].identity[0].principal_id : azurerm_windows_virtual_machine.this[0].identity[0].principal_id
}
