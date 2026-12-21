locals {
  is_linux      = var.os_type == "Linux"
  vm_id         = local.is_linux ? azurerm_linux_virtual_machine.this[0].id : azurerm_windows_virtual_machine.this[0].id
  identity_type = length(var.identity_ids) > 0 ? "SystemAssigned, UserAssigned" : "SystemAssigned"
}

# No public IP: the VM is only reachable from the private network.
resource "azurerm_network_interface" "this" {
  name                = "nic-${var.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

# Linux: SSH key only, password login is off.
resource "azurerm_linux_virtual_machine" "this" {
  count = local.is_linux ? 1 : 0

  name                            = var.name
  location                        = var.location
  resource_group_name             = var.resource_group_name
  size                            = var.size
  zone                            = var.zone
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.this.id]
  encryption_at_host_enabled      = var.encryption_at_host_enabled
  secure_boot_enabled             = var.trusted_launch_enabled
  vtpm_enabled                    = var.trusted_launch_enabled
  patch_mode                      = "AutomaticByPlatform"
  patch_assessment_mode           = "AutomaticByPlatform"
  tags                            = var.tags

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  os_disk {
    name                 = "osdisk-${var.name}"
    storage_account_type = var.os_disk.storage_account_type
    disk_size_gb         = var.os_disk.disk_size_gb
    caching              = var.os_disk.caching
  }

  source_image_reference {
    publisher = var.source_image_reference.publisher
    offer     = var.source_image_reference.offer
    sku       = var.source_image_reference.sku
    version   = var.source_image_reference.version
  }

  identity {
    type         = local.identity_type
    identity_ids = var.identity_ids
  }

  # Managed storage account: no storage to create or expose.
  boot_diagnostics {}

  lifecycle {
    precondition {
      condition     = var.admin_ssh_public_key != null
      error_message = "admin_ssh_public_key is required for a Linux VM."
    }
  }
}

resource "azurerm_windows_virtual_machine" "this" {
  count = local.is_linux ? 0 : 1

  name                       = var.name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  size                       = var.size
  zone                       = var.zone
  admin_username             = var.admin_username
  admin_password             = var.admin_password
  network_interface_ids      = [azurerm_network_interface.this.id]
  encryption_at_host_enabled = var.encryption_at_host_enabled
  secure_boot_enabled        = var.trusted_launch_enabled
  vtpm_enabled               = var.trusted_launch_enabled
  patch_mode                 = "AutomaticByPlatform"
  patch_assessment_mode      = "AutomaticByPlatform"
  tags                       = var.tags

  os_disk {
    name                 = "osdisk-${var.name}"
    storage_account_type = var.os_disk.storage_account_type
    disk_size_gb         = var.os_disk.disk_size_gb
    caching              = var.os_disk.caching
  }

  source_image_reference {
    publisher = var.source_image_reference.publisher
    offer     = var.source_image_reference.offer
    sku       = var.source_image_reference.sku
    version   = var.source_image_reference.version
  }

  identity {
    type         = local.identity_type
    identity_ids = var.identity_ids
  }

  boot_diagnostics {}

  lifecycle {
    precondition {
      condition     = var.admin_password != null
      error_message = "admin_password is required for a Windows VM."
    }
  }
}

resource "azurerm_managed_disk" "data" {
  for_each = var.data_disks

  name                 = "disk-${var.name}-${each.key}"
  location             = var.location
  resource_group_name  = var.resource_group_name
  storage_account_type = each.value.storage_account_type
  create_option        = "Empty"
  disk_size_gb         = each.value.disk_size_gb
  # Zone-redundant disks have no zone; the others follow the VM zone.
  zone = endswith(each.value.storage_account_type, "ZRS") ? null : var.zone
  tags = var.tags
}

resource "azurerm_virtual_machine_data_disk_attachment" "data" {
  for_each = var.data_disks

  managed_disk_id    = azurerm_managed_disk.data[each.key].id
  virtual_machine_id = local.vm_id
  lun                = each.value.lun
  caching            = each.value.caching
}

# Entra ID login: access is granted with Azure roles instead of local accounts.
resource "azurerm_virtual_machine_extension" "entra_login" {
  count = var.entra_id_login_enabled ? 1 : 0

  name                       = local.is_linux ? "AADSSHLoginForLinux" : "AADLoginForWindows"
  virtual_machine_id         = local.vm_id
  publisher                  = "Microsoft.Azure.ActiveDirectory"
  type                       = local.is_linux ? "AADSSHLoginForLinux" : "AADLoginForWindows"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  tags                       = var.tags
}

# VMs expose metrics only, no log categories.
resource "azurerm_monitor_diagnostic_setting" "this" {
  count = var.log_analytics_workspace_id == null ? 0 : 1

  name                       = "diag-${var.name}"
  target_resource_id         = local.vm_id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_metric {
    category = "AllMetrics"
  }
}
