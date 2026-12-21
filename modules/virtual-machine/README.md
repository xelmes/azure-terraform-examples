# virtual-machine

Linux or Windows VM with a private network interface only, managed disks, a managed identity, Entra ID login, managed boot diagnostics and platform patching.

## Usage

```hcl
module "vm_jump" {
  source = "../../modules/virtual-machine"

  name                = "vm-shop-prod-euw-001"
  resource_group_name = "rg-shop-prod-euw-001"
  location            = "westeurope"
  os_type             = "Linux"
  zone                = "1"
  subnet_id           = module.spoke.subnet_ids["snet-vm"]

  source_image_reference = {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
  }

  admin_ssh_public_key = file("~/.ssh/id_ed25519.pub")

  data_disks = {
    data = { lun = 0, disk_size_gb = 128 }
  }
}
```

For Windows, set `os_type = "Windows"`, a Windows image (for example `MicrosoftWindowsServer` / `WindowsServer` / `2022-datacenter-azure-edition`) and `admin_password` from a secret store, never in plain text.

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `os_type` | `Linux` or `Windows`. | required |
| `source_image_reference` | Marketplace image (`publisher`, `offer`, `sku`, `version`). | required |
| `subnet_id` | Subnet of the network interface. | required |
| `size` | VM size. | `Standard_D2s_v5` |
| `zone` | Availability zone. | `null` |
| `admin_ssh_public_key` | SSH public key (Linux, required). | `null` |
| `admin_password` | Administrator password (Windows, required, sensitive). | `null` |
| `os_disk` | `storage_account_type`, `disk_size_gb`, `caching`. | `Premium_LRS`, image size, `ReadWrite` |
| `data_disks` | Map of `lun`, `disk_size_gb`, `storage_account_type`, `caching`. | `{}` |
| `encryption_at_host_enabled` | Encryption at host (feature must be registered). | `false` |
| `trusted_launch_enabled` | Secure boot and vTPM. | `true` |
| `identity_ids` | Extra user-assigned identities. | `[]` |
| `entra_id_login_enabled` | Entra ID login extension. | `true` |
| `log_analytics_workspace_id` | Workspace for VM metrics. | `null` |

Disk types are validated: `Standard_LRS`, `StandardSSD_LRS`, `StandardSSD_ZRS`, `Premium_LRS`, `Premium_ZRS`.

Outputs: `id`, `name`, `private_ip_address`, `principal_id`.

## Security by default

- No public IP: reach the VM through the private network (VPN, ExpressRoute or a jump host).
- Linux accepts SSH keys only, password login is off.
- With Entra ID login, users sign in with their Entra identity and need the `Virtual Machine User Login` or `Virtual Machine Administrator Login` role.
- Trusted launch (secure boot and vTPM) is on. Managed disks are encrypted at rest by the platform.
- Patches are installed by the platform (`AutomaticByPlatform`) with periodic assessment.
