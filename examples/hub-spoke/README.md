# Hub and spoke example

A complete root configuration that combines the modules of this repository: one hub with Azure Firewall, one spoke with an App Service, a Key Vault, a storage account and a Linux VM, all private. Every name comes from the [naming](../../modules/naming/) module, and the environment comes from the pipeline stage.

## What it builds

```text
 rg-hub-<env>-euw-001                          rg-shop-<env>-euw-001
+------------------------------------+        +------------------------------------------+
| vnet-hub-<env>-euw-001             |        | vnet-shop-<env>-euw-001                  |
|                                    |  VNet  |                                          |
|  AzureFirewallSubnet               | peering|  snet-app (delegated)                    |
|    afw-hub-<env>-euw-001  <--------+--------+--  app-shop-...  (VNet integration)      |
|    DNS proxy, 0.0.0.0/0 next hop   |        |                                          |
|                                    |        |  snet-private-endpoints                  |
|  snet-private-endpoints            |        |    pe: app, kv, st (blob)                |
|    pe: AMPLS                       |        |                                          |
|                                    |        |  snet-vm                                 |
|  log-hub-<env>-euw-001 + AMPLS     |        |    vm-shop-<env>-euw-001 (no public IP)  |
|  privatelink.* DNS zones           |        |                                          |
|  (linked to the hub VNet)          |        |  appi-shop-...   budget-shop-...         |
+------------------------------------+        |  rt-shop-...: 0.0.0.0/0 -> firewall      |
                                              +------------------------------------------+
```

- The spoke sends all outbound traffic to the hub firewall, which only lets OS updates out.
- The spoke uses the firewall as DNS server: the DNS proxy resolves the `privatelink.*` zones of the hub.
- Logs and metrics of every resource go to the hub Log Analytics workspace through the Azure Monitor Private Link Scope.
- In `prod`, the App Service plan runs 3 zone balanced instances and the storage is ZRS; other environments use one small instance and LRS.

## Environment from the pipeline

`environment` has no default and is not in the tfvars file. The pipeline sets `TF_VAR_environment` from the stage name (`dev`, `test`, `prod`), so the same code gives `rg-shop-dev-euw-001` in the dev stage and `rg-shop-prod-euw-001` in the prod stage. See [pipelines](../../pipelines/).

## Run it locally

```sh
cp terraform.tfvars.example terraform.tfvars    # then fill in your values
cp backend.hcl.example backend-dev.hcl          # state storage of the dev environment

export ARM_SUBSCRIPTION_ID="<subscription-id>"
export TF_VAR_environment="dev"

terraform init -backend-config=backend-dev.hcl
terraform plan -out=tfplan
terraform apply tfplan
```

To try it without a state storage account, run `terraform init -backend=false` and `terraform validate`.

## Inputs

| Name | Description | Default |
| --- | --- | --- |
| `environment` | `dev`, `test`, `acc`, `uat` or `prod`, from `TF_VAR_environment` | required |
| `workload` | Short workload name | `"shop"` |
| `location` | Azure region | `"westeurope"` |
| `hub_address_space` | Hub VNet range, a /22 | `"10.0.0.0/22"` |
| `spoke_address_space` | Spoke VNet range, a /22 | `"10.1.0.0/22"` |
| `admin_ssh_public_key` | SSH public key of the VM administrator | required |
| `budget_amount` | Monthly budget of the spoke resource group | `500` |
| `budget_start_date` | First day of the budget, for example `2027-01-01T00:00:00Z` | required |
| `budget_alert_emails` | Who gets the budget alerts | `[]` |

Outputs: `names`, `firewall_private_ip`, `app_default_hostname`, `key_vault_uri`, `vm_private_ip`.

## Notes

- Globally unique names (`kv`, `st`, `app`) end with a 4 character suffix taken from a hash of the subscription ID: stable between runs, different between subscriptions.
- The Azure Firewall private IP is the fourth address of its subnet. The example computes it with `cidrhost` so the spoke route table is known at plan time on the first apply.
- The identity that runs Terraform gets `Key Vault Administrator` on the vault, and the web app gets `Key Vault Secrets User`.
- Public access is off on the services. Run Terraform from an agent that can reach the private endpoints (a self-hosted agent in a network peered with the hub), or the storage data plane calls fail.
- The VM has no public IP. Reach it from a network connected to the hub (VPN, ExpressRoute) and sign in with Entra ID (`az ssh vm`).
