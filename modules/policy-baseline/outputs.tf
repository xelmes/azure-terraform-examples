output "assignment_ids" {
  description = "Policy assignment IDs, by assignment name."
  value = merge(
    { for k, a in azurerm_management_group_policy_assignment.this : k => a.id },
    { for k, a in azurerm_subscription_policy_assignment.this : k => a.id },
    { for k, a in azurerm_resource_group_policy_assignment.this : k => a.id },
  )
}
