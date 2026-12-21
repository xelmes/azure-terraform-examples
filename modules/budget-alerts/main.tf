locals {
  # Chosen from a plain variable, so the plan works even when scope_id is only known after apply.
  is_resource_group = var.scope_type == "resource_group"

  notifications = concat(
    [for t in var.actual_thresholds : { threshold = t, type = "Actual" }],
    [for t in var.forecasted_thresholds : { threshold = t, type = "Forecasted" }],
  )
}

resource "azurerm_monitor_action_group" "this" {
  name                = "ag-${var.name}"
  resource_group_name = var.resource_group_name
  short_name          = var.action_group_short_name
  tags                = var.tags

  dynamic "email_receiver" {
    for_each = var.alert_emails
    content {
      name                    = "email-${email_receiver.key}"
      email_address           = email_receiver.value
      use_common_alert_schema = true
    }
  }

  # Only the number of URLs is made non sensitive, the URLs stay hidden.
  dynamic "webhook_receiver" {
    for_each = range(nonsensitive(length(var.webhook_urls)))
    content {
      name                    = "webhook-${webhook_receiver.value}"
      service_uri             = var.webhook_urls[webhook_receiver.value]
      use_common_alert_schema = true
    }
  }

  lifecycle {
    precondition {
      condition     = length(var.alert_emails) + nonsensitive(length(var.webhook_urls)) > 0
      error_message = "Provide at least one e-mail address or webhook URL."
    }
  }
}

resource "azurerm_consumption_budget_subscription" "this" {
  count = local.is_resource_group ? 0 : 1

  name            = var.name
  subscription_id = var.scope_id
  amount          = var.amount
  time_grain      = var.time_grain

  time_period {
    start_date = var.start_date
    end_date   = var.end_date
  }

  # Actual alerts fire on spend so far, forecasted ones on the predicted total.
  dynamic "notification" {
    for_each = local.notifications
    content {
      enabled        = true
      threshold      = notification.value.threshold
      threshold_type = notification.value.type
      operator       = "GreaterThanOrEqualTo"
      contact_groups = [azurerm_monitor_action_group.this.id]
    }
  }

  lifecycle {
    # Azure sets an end date when none is given, so do not fight it.
    ignore_changes = [time_period[0].end_date]

    precondition {
      condition     = length(local.notifications) <= 5
      error_message = "Azure allows at most 5 notifications per budget (actual and forecasted together)."
    }
  }
}

resource "azurerm_consumption_budget_resource_group" "this" {
  count = local.is_resource_group ? 1 : 0

  name              = var.name
  resource_group_id = var.scope_id
  amount            = var.amount
  time_grain        = var.time_grain

  time_period {
    start_date = var.start_date
    end_date   = var.end_date
  }

  dynamic "notification" {
    for_each = local.notifications
    content {
      enabled        = true
      threshold      = notification.value.threshold
      threshold_type = notification.value.type
      operator       = "GreaterThanOrEqualTo"
      contact_groups = [azurerm_monitor_action_group.this.id]
    }
  }

  lifecycle {
    ignore_changes = [time_period[0].end_date]

    precondition {
      condition     = length(local.notifications) <= 5
      error_message = "Azure allows at most 5 notifications per budget (actual and forecasted together)."
    }
  }
}
