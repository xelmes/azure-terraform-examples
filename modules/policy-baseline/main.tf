locals {
  scope_kind = (
    can(regex("(?i)^/providers/Microsoft.Management/managementGroups/[^/]+$", var.scope_id)) ? "management_group" :
    can(regex("(?i)^/subscriptions/[^/]+$", var.scope_id)) ? "subscription" : "resource_group"
  )

  # Parameters are JSON strings so every entry has the same type.
  assignments = merge(
    { for key, id in var.public_access_policy_definition_ids : "pb-${key}-public" => {
      display_name         = "Policy baseline: public network access disabled (${key})"
      policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/${id}"
      parameters           = jsonencode({ effect = { value = var.effect } })
    } },
    length(var.allowed_locations) == 0 ? {} : {
      "pb-locations" = {
        display_name         = "Policy baseline: allowed locations"
        policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/${var.allowed_locations_policy_definition_id}"
        parameters           = jsonencode({ listOfAllowedLocations = { value = var.allowed_locations } })
      }
    },
    # shortcut: names are cut to 24 characters (management group limit), keep tag names distinct in their first 17 characters.
    { for tag in var.required_tags : substr("pb-tag-${lower(tag)}", 0, 24) => {
      display_name         = "Policy baseline: require tag ${tag}"
      policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/${var.required_tag_policy_definition_id}"
      parameters           = jsonencode({ tagName = { value = tag } })
    } },
  )

  # Audit mode keeps every assignment but does not block deployments.
  enforce = var.effect == "Deny"
}

resource "azurerm_management_group_policy_assignment" "this" {
  for_each = local.scope_kind == "management_group" ? local.assignments : {}

  name                 = each.key
  display_name         = each.value.display_name
  management_group_id  = var.scope_id
  policy_definition_id = each.value.policy_definition_id
  parameters           = each.value.parameters
  enforce              = local.enforce
  not_scopes           = var.not_scopes
}

resource "azurerm_subscription_policy_assignment" "this" {
  for_each = local.scope_kind == "subscription" ? local.assignments : {}

  name                 = each.key
  display_name         = each.value.display_name
  subscription_id      = var.scope_id
  policy_definition_id = each.value.policy_definition_id
  parameters           = each.value.parameters
  enforce              = local.enforce
  not_scopes           = var.not_scopes
}

resource "azurerm_resource_group_policy_assignment" "this" {
  for_each = local.scope_kind == "resource_group" ? local.assignments : {}

  name                 = each.key
  display_name         = each.value.display_name
  resource_group_id    = var.scope_id
  policy_definition_id = each.value.policy_definition_id
  parameters           = each.value.parameters
  enforce              = local.enforce
  not_scopes           = var.not_scopes
}
