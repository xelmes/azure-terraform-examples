output "id" {
  description = "Resource ID of the budget."
  value       = local.is_resource_group ? azurerm_consumption_budget_resource_group.this[0].id : azurerm_consumption_budget_subscription.this[0].id
}

output "name" {
  description = "Name of the budget."
  value       = var.name
}

output "action_group_id" {
  description = "Resource ID of the action group that sends the alerts."
  value       = azurerm_monitor_action_group.this.id
}
