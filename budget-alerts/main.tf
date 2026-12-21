data "azurerm_subscription" "current" {}

resource "azurerm_resource_group" "this" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_monitor_action_group" "budget" {
  name                = "ag-${var.budget_name}"
  resource_group_name = azurerm_resource_group.this.name
  short_name          = "budget"
  tags                = var.tags

  dynamic "email_receiver" {
    for_each = var.alert_emails
    content {
      name                    = "email-${email_receiver.key}"
      email_address           = email_receiver.value
      use_common_alert_schema = true
    }
  }
}

resource "azurerm_consumption_budget_subscription" "this" {
  name            = var.budget_name
  subscription_id = data.azurerm_subscription.current.id
  amount          = var.budget_amount
  time_grain      = "Monthly"

  time_period {
    start_date = var.start_date
  }

  # Alerts on what has already been spent.
  dynamic "notification" {
    for_each = var.actual_thresholds
    content {
      enabled        = true
      threshold      = notification.value
      threshold_type = "Actual"
      operator       = "GreaterThanOrEqualTo"
      contact_groups = [azurerm_monitor_action_group.budget.id]
    }
  }

  # Alerts when Azure forecasts the month will end above the threshold.
  dynamic "notification" {
    for_each = var.forecasted_thresholds
    content {
      enabled        = true
      threshold      = notification.value
      threshold_type = "Forecasted"
      operator       = "GreaterThanOrEqualTo"
      contact_groups = [azurerm_monitor_action_group.budget.id]
    }
  }

  # Azure may adjust the end date on its side, so do not fight it.
  lifecycle {
    ignore_changes = [time_period[0].end_date]
  }
}
