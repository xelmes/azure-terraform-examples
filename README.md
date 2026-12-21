# Azure Terraform modules: private hub & spoke

A library of reusable Terraform modules to build an Azure hub & spoke network where every service is private. Public access is off by default, traffic goes through private endpoints, and private DNS zones live once in the hub.

## Architecture

```text
                    +------------------------------------+
                    |                HUB                 |
                    |  private DNS zones (privatelink.*) |
                    |  Log Analytics + AMPLS             |
                    |  shared private endpoints          |
                    +-----------------+------------------+
                                      |
                 VNet peering         |          VNet peering
          +---------------------------+---------------------------+
          |                                                       |
+---------+-----------------+                       +-------------+-------------+
|         SPOKE A           |                       |         SPOKE B           |
|  app subnet               |                       |  app subnet               |
|  private endpoint subnet  |                       |  private endpoint subnet  |
|  Key Vault, Storage, SQL  |                       |  ACR, PostgreSQL, VMs     |
|  App Service (PE only)    |                       |  (PE only)                |
+---------------------------+                       +---------------------------+
```

Each spoke reaches its services through private endpoints. Name resolution works everywhere because the `privatelink.*` zones are linked to the hub and to every spoke.

## Modules

| Module | What it builds |
| --- | --- |
| [hub-network](modules/hub-network/) | Hub virtual network and its shared subnets |
| [spoke-network](modules/spoke-network/) | Spoke virtual network, subnets and peering with the hub |
| [private-dns-zones](modules/private-dns-zones/) | The `privatelink.*` zones, created once and linked to the hub and spokes |
| [private-endpoint](modules/private-endpoint/) | A generic private endpoint attached to the right DNS zones |
| [key-vault](modules/key-vault/) | Key Vault with RBAC, purge protection and a private endpoint |
| [storage-account](modules/storage-account/) | Storage account without shared keys or public access |
| [container-registry](modules/container-registry/) | Container registry reachable only through its private endpoint |
| [sql-database](modules/sql-database/) | Azure SQL server and database with Entra ID authentication |
| [postgresql-flexible](modules/postgresql-flexible/) | PostgreSQL flexible server in private access |
| [app-service](modules/app-service/) | App Service with a private inbound endpoint and VNet integration |
| [virtual-machine](modules/virtual-machine/) | Linux or Windows virtual machine without public IP |
| [log-analytics](modules/log-analytics/) | Log Analytics workspace with an optional Azure Monitor Private Link Scope |
| [application-insights](modules/application-insights/) | Workspace-based Application Insights linked to the AMPLS |
| [budget-alerts](modules/budget-alerts/) | Budget on a subscription or resource group, with actual and forecasted alerts |
| [policy-baseline](modules/policy-baseline/) | Built-in Azure Policy assignments that keep services private |

Ready to run root configurations that combine the modules are in [examples](examples/).

## Secure by default

- Public network access is off on every service that allows it.
- Services are reached through private endpoints. The DNS zones are created only in the hub, never in a service module.
- Local authentication and access keys are off when the service allows it: Entra ID instead.
- TLS 1.2 minimum, encryption and delete protection on when they exist.
- With `log_analytics_workspace_id`, every module sends all its logs and metrics to Log Analytics.
- Nothing is hard coded: no subscription or tenant ID, no public IP, no customer name.

## Requirements

- Terraform 1.6 or later
- AzureRM provider 4.x (`~> 4.42`)
- An Azure subscription and a signed-in identity (`az login`, or a service principal or managed identity through the usual `ARM_*` environment variables)

Modules do not declare a provider block. Since AzureRM 4.0, the provider needs a subscription ID: set `ARM_SUBSCRIPTION_ID` or `subscription_id` in the provider block of your root configuration.

## Usage

```hcl
module "log_analytics" {
  source              = "github.com/xelmes/azure-terraform-examples//modules/log-analytics"
  name                = "log-hub-example"
  resource_group_name = "rg-hub-example"
  location            = "westeurope"
}
```

Pin a tag or commit with `?ref=` for real environments, and use a remote backend for the state.

## CI

The [validate workflow](.github/workflows/validate.yml) runs `terraform fmt -check -recursive`, then `terraform init -backend=false` and `terraform validate` on every folder under `modules/` and `examples/`. It needs no Azure credentials.

## Read more

- Azure cloud expertise: https://xelmes.com/en/expertise/azure-cloud/
- Budgets and cost alerts in a FinOps routine: https://xelmes.com/en/articles/azure-budgets-cost-alerts/

## License

[MIT](LICENSE)

---

Made by XELMES, Azure, DevOps and FinOps consulting · https://xelmes.com/en/
