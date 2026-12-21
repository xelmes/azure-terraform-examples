# Azure Terraform modules: private hub & spoke

A library of reusable Terraform modules to build an Azure hub & spoke network where every service is private. Public access is off by default, traffic goes through private endpoints, and private DNS zones live once in the hub.

## Architecture

```text
                    +------------------------------------+
                    |                HUB                 |
                    |  Azure Firewall (DNS proxy)        |
                    |  private DNS zones (privatelink.*) |
                    |  Log Analytics + AMPLS             |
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

Each spoke reaches its services through private endpoints and sends its outbound traffic to the hub firewall. Spokes use the firewall as DNS server: its DNS proxy resolves the `privatelink.*` zones linked to the hub.

## Modules

| Module | What it builds |
| --- | --- |
| [naming](modules/naming/) | Resource names per environment and region (CAF abbreviations) and base tags, no Azure resource |
| [hub-network](modules/hub-network/) | Hub VNet with optional Azure Firewall and policy, VPN or ExpressRoute gateway, DDoS plan and flow logs |
| [spoke-network](modules/spoke-network/) | Spoke VNet with one NSG per subnet, a default route to the hub firewall and peering with the hub |
| [private-dns-zones](modules/private-dns-zones/) | The `privatelink.*` zones, created once in the hub and linked to the VNets you pass |
| [private-endpoint](modules/private-endpoint/) | A generic private endpoint attached to the right DNS zones |
| [key-vault](modules/key-vault/) | Key Vault with RBAC, purge protection and a private endpoint |
| [storage-account](modules/storage-account/) | Storage account without shared keys or public access, one private endpoint per sub-resource |
| [container-registry](modules/container-registry/) | Premium container registry without admin user, reachable only through its private endpoint |
| [sql-database](modules/sql-database/) | Azure SQL server and databases with Entra ID only authentication and audit |
| [postgresql-flexible](modules/postgresql-flexible/) | PostgreSQL flexible server with a private endpoint and Entra ID only authentication |
| [app-service](modules/app-service/) | Linux App Service plan and web app with a private endpoint, VNet integration and slots |
| [virtual-machine](modules/virtual-machine/) | Linux or Windows virtual machine without public IP, with Entra ID login |
| [log-analytics](modules/log-analytics/) | Log Analytics workspace with an optional Azure Monitor Private Link Scope |
| [application-insights](modules/application-insights/) | Workspace-based Application Insights linked to the AMPLS |
| [budget-alerts](modules/budget-alerts/) | Budget on a subscription or resource group, with actual and forecasted alerts |
| [policy-baseline](modules/policy-baseline/) | Built-in Azure Policy assignments that keep services private |

## Example and pipelines

- [examples/hub-spoke](examples/hub-spoke/): a complete root configuration with a hub (firewall, DNS zones, Log Analytics and AMPLS) and a spoke (App Service, Key Vault, storage, Application Insights, Linux VM, budget). Every name comes from the naming module.
- [pipelines](pipelines/): an Azure DevOps pipeline and a GitHub Actions workflow for that example. Each stage (dev, test, prod) sets `TF_VAR_environment`, plans, then applies after approval, with workload identity federation (OIDC) and one state backend per environment.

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
module "naming" {
  source      = "github.com/xelmes/azure-terraform-examples//modules/naming"
  workload    = "shop"
  environment = var.environment # from TF_VAR_environment, set by the pipeline stage
  location    = "westeurope"
}

module "log_analytics" {
  source              = "github.com/xelmes/azure-terraform-examples//modules/log-analytics"
  name                = module.naming.names.log # log-shop-dev-euw-001
  resource_group_name = module.naming.names.rg
  location            = "westeurope"
  tags                = module.naming.tags
}
```

Pin a tag or commit with `?ref=` for real environments, and use a remote backend for the state.

## CI

The [validate workflow](.github/workflows/validate.yml) runs `terraform fmt -check -recursive`, then `terraform init -backend=false` and `terraform validate` on every folder under `modules/` and `examples/`, and `terraform test` where a `tests/` folder exists. It needs no Azure credentials.

## Read more

- Azure cloud expertise: https://xelmes.com/en/expertise/azure-cloud/
- Budgets and cost alerts in a FinOps routine: https://xelmes.com/en/articles/azure-budgets-cost-alerts/

## License

[MIT](LICENSE)

---

Made by XELMES, Azure, DevOps and FinOps consulting · https://xelmes.com/en/
