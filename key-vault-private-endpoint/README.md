# Key Vault with a private endpoint

A Key Vault that can only be reached from your virtual network.

## Why

A Key Vault with a public endpoint is exposed to the internet, even when access policies are strict. This example closes that door and keeps the vault auditable:

- **No public access**: `public_network_access_enabled = false` and a network ACL that denies by default.
- **Azure RBAC** for secrets, keys and certificates (`rbac_authorization_enabled = true`) instead of access policies, so permissions live in the same place as the rest of your Azure roles.
- **Purge protection** with a 90-day soft delete, so a deleted vault or secret cannot be purged before the retention period ends.
- **Private endpoint** in a dedicated subnet, with the `privatelink.vaultcore.azure.net` private DNS zone linked to the VNet. Inside the VNet, `<vault>.vault.azure.net` resolves to the private IP.
- **Diagnostic settings** that send audit logs and metrics to a Log Analytics workspace.

The identity that runs Terraform gets the `Key Vault Administrator` role on the vault. Remove or replace that role assignment if you manage access another way.

## Usage

```sh
cp terraform.tfvars.example terraform.tfvars   # set a globally unique key_vault_name
terraform init
terraform apply
```

Because public access is off, you can only read or write secrets from inside the VNet (or a network peered to it that uses the same private DNS zone). The control plane (creating the vault, roles, diagnostics) still works from anywhere through Azure Resource Manager.

Purge protection cannot be turned off once it is on. After `terraform destroy`, the vault name stays reserved until the soft delete period ends.

## Inputs

| Name | Description | Default |
| --- | --- | --- |
| `resource_group_name` | Resource group created by the example | required |
| `key_vault_name` | Globally unique vault name, 3 to 24 characters | required |
| `location` | Azure region | `westeurope` |
| `vnet_address_space` | VNet address space | `["10.10.0.0/16"]` |
| `private_endpoint_subnet_prefix` | Subnet for the private endpoint | `10.10.1.0/24` |
| `log_retention_days` | Log Analytics retention | `30` |
| `tags` | Tags on every resource | `{}` |

## Outputs

`key_vault_id`, `key_vault_uri`, `private_endpoint_ip`, `virtual_network_id`, `log_analytics_workspace_id`.

## Need help with Azure?

XELMES designs and secures Azure platforms: https://xelmes.com/en/expertise/azure-cloud/
