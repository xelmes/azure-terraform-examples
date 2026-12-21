locals {
  # Data services that exist for each account kind, for the diagnostic settings.
  services = {
    StorageV2        = ["blobServices", "fileServices", "queueServices", "tableServices"]
    BlockBlobStorage = ["blobServices"]
    FileStorage      = ["fileServices"]
  }[var.account_kind]
}

# Entra ID only (no shared keys), HTTPS and TLS 1.2, no anonymous blob access.
resource "azurerm_storage_account" "this" {
  name                            = var.name
  resource_group_name             = var.resource_group_name
  location                        = var.location
  account_kind                    = var.account_kind
  account_tier                    = var.account_tier
  account_replication_type        = var.account_replication_type
  access_tier                     = var.account_kind == "FileStorage" ? null : var.access_tier
  is_hns_enabled                  = var.is_hns_enabled
  shared_access_key_enabled       = false
  default_to_oauth_authentication = true
  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = var.public_network_access_enabled
  tags                            = var.tags

  # Deny by default, even if public access is turned on later.
  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }

  # Blob protection does not apply to file-only accounts.
  dynamic "blob_properties" {
    for_each = var.account_kind == "FileStorage" ? [] : [1]
    content {
      versioning_enabled = var.versioning_enabled

      delete_retention_policy {
        days = var.blob_soft_delete_days
      }

      container_delete_retention_policy {
        days = var.container_soft_delete_days
      }
    }
  }

  lifecycle {
    precondition {
      condition     = !(var.is_hns_enabled && var.versioning_enabled)
      error_message = "Blob versioning is not supported with the hierarchical namespace: set versioning_enabled = false."
    }
  }
}

resource "azurerm_storage_container" "this" {
  for_each              = toset(var.containers)
  name                  = each.value
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = "private"
}

resource "azurerm_private_endpoint" "this" {
  for_each            = var.private_endpoints
  name                = "pe-${var.name}-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = each.value.subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-${var.name}-${each.key}"
    private_connection_resource_id = azurerm_storage_account.this.id
    subresource_names              = [each.key]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = each.value.private_dns_zone_ids
  }
}

# The account itself only exposes metrics; logs live on each data service.
resource "azurerm_monitor_diagnostic_setting" "account" {
  count                      = var.log_analytics_workspace_id == null ? 0 : 1
  name                       = "diag-${var.name}"
  target_resource_id         = azurerm_storage_account.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_metric {
    category = "Transaction"
  }
}

resource "azurerm_monitor_diagnostic_setting" "service" {
  for_each                   = var.log_analytics_workspace_id == null ? toset([]) : toset(local.services)
  name                       = "diag-${var.name}"
  target_resource_id         = "${azurerm_storage_account.this.id}/${each.value}/default"
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "Transaction"
  }
}
