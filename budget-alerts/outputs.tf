output "budget_id" {
  description = "Resource ID of the subscription budget."
  value       = azurerm_consumption_budget_subscription.this.id
}

output "action_group_id" {
  description = "Resource ID of the action group that sends the e-mails."
  value       = azurerm_monitor_action_group.budget.id
}
