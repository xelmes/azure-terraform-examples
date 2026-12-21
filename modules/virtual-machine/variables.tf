variable "name" {
  description = "Name of the VM. Windows computer names are limited to 15 characters."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the VM."
  type        = string
}

variable "location" {
  description = "Azure region of the VM."
  type        = string
}

variable "tags" {
  description = "Tags added to every resource."
  type        = map(string)
  default     = {}
}

variable "os_type" {
  description = "Operating system: Linux or Windows."
  type        = string

  validation {
    condition     = contains(["Linux", "Windows"], var.os_type)
    error_message = "os_type must be Linux or Windows."
  }
}

variable "size" {
  description = "VM size."
  type        = string
  default     = "Standard_D2s_v5"
}

variable "source_image_reference" {
  description = "Marketplace image of the VM. Use a Gen2 image when trusted launch is on."
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = optional(string, "latest")
  })
}

variable "zone" {
  description = "Availability zone of the VM (1, 2 or 3). Null means no zone."
  type        = string
  default     = null
}

variable "subnet_id" {
  description = "ID of the subnet of the network interface."
  type        = string
}

variable "admin_username" {
  description = "Local administrator user name."
  type        = string
  default     = "azureadmin"
}

variable "admin_ssh_public_key" {
  description = "SSH public key of the administrator. Required for Linux."
  type        = string
  default     = null
}

variable "admin_password" {
  description = "Password of the administrator. Required for Windows, ignored for Linux."
  type        = string
  default     = null
  sensitive   = true
}

variable "os_disk" {
  description = "OS disk settings."
  type = object({
    storage_account_type = optional(string, "Premium_LRS")
    disk_size_gb         = optional(number) # null keeps the image size
    caching              = optional(string, "ReadWrite")
  })
  default = {}

  validation {
    condition     = contains(["Standard_LRS", "StandardSSD_LRS", "StandardSSD_ZRS", "Premium_LRS", "Premium_ZRS"], var.os_disk.storage_account_type)
    error_message = "os_disk.storage_account_type must be Standard_LRS, StandardSSD_LRS, StandardSSD_ZRS, Premium_LRS or Premium_ZRS."
  }

  validation {
    condition     = contains(["None", "ReadOnly", "ReadWrite"], var.os_disk.caching)
    error_message = "os_disk.caching must be None, ReadOnly or ReadWrite."
  }
}

variable "data_disks" {
  description = "Data disks, keyed by a short name used in the disk name."
  type = map(object({
    lun                  = number
    disk_size_gb         = number
    storage_account_type = optional(string, "Premium_LRS")
    caching              = optional(string, "ReadOnly")
  }))
  default = {}

  validation {
    condition = alltrue([
      for d in var.data_disks : contains(["Standard_LRS", "StandardSSD_LRS", "StandardSSD_ZRS", "Premium_LRS", "Premium_ZRS"], d.storage_account_type)
    ])
    error_message = "Data disk storage_account_type must be Standard_LRS, StandardSSD_LRS, StandardSSD_ZRS, Premium_LRS or Premium_ZRS."
  }

  validation {
    condition     = alltrue([for d in var.data_disks : contains(["None", "ReadOnly", "ReadWrite"], d.caching)])
    error_message = "Data disk caching must be None, ReadOnly or ReadWrite."
  }
}

variable "encryption_at_host_enabled" {
  description = "Encrypt temp disk and caches on the host. The EncryptionAtHost feature must be registered on the subscription."
  type        = bool
  default     = false
}

variable "trusted_launch_enabled" {
  description = "Turn on secure boot and vTPM (trusted launch). Needs a Gen2 image."
  type        = bool
  default     = true
}

variable "identity_ids" {
  description = "User-assigned managed identities. A system-assigned identity is always created."
  type        = list(string)
  default     = []
}

variable "entra_id_login_enabled" {
  description = "Install the Entra ID login extension (AADSSHLoginForLinux or AADLoginForWindows)."
  type        = bool
  default     = true
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace for VM metrics. Null disables diagnostics."
  type        = string
  default     = null
}
