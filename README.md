# Azure Terraform examples

Small, working Terraform examples for common Azure security and FinOps setups. Each folder is a standalone root module: copy it, fill in the variables, run `terraform apply`.

| Example | What it builds |
| --- | --- |
| [modules/key-vault](modules/key-vault/) | Key Vault module: public access off, Azure RBAC, purge protection, optional private endpoint and diagnostics. |
| [modules/storage-account](modules/storage-account/) | Storage account module: no shared keys, TLS 1.2, versioning and soft delete, one private endpoint per sub-resource, optional containers and diagnostics. |
| [modules/container-registry](modules/container-registry/) | Container registry module: Premium, no admin user, zone redundancy, retention, optional geo-replication, private endpoint and diagnostics. |
| [modules/sql-database](modules/sql-database/) | Azure SQL module: Entra ID authentication only, TLS 1.2, databases as a map, audit to Log Analytics, private endpoint. |
| [modules/postgresql-flexible](modules/postgresql-flexible/) | PostgreSQL flexible server module: private endpoint networking, Entra ID only, TLS 1.2, geo backups, optional zone redundant HA. |
| [modules/app-service](modules/app-service/) | App Service module: Linux plan (or an existing one) and web app, HTTPS only, TLS 1.2, no basic auth, VNet integration, private endpoints, slots. |
| [budget-alerts](budget-alerts/) | Monthly subscription budget with alerts on actual and forecasted spend, delivered by e-mail through an action group. |

## Requirements

- Terraform 1.6 or later
- AzureRM provider 4.x (`~> 4.42`)
- An Azure subscription and a signed-in identity (`az login`, or a service principal or managed identity through the usual `ARM_*` environment variables)

Since AzureRM 4.0, the provider needs a subscription ID. Set it with `export ARM_SUBSCRIPTION_ID=<your-subscription-id>` or with `subscription_id` in the provider block.

## Usage

```sh
cd budget-alerts
cp terraform.tfvars.example terraform.tfvars   # then edit the values
terraform init
terraform plan
terraform apply
```

These examples use local state to stay short. For real environments, configure a remote backend (for example an Azure Storage account) before you apply.

## CI

The [validate workflow](.github/workflows/validate.yml) runs `terraform fmt -check` and `terraform validate` on every example. It uses `terraform init -backend=false` and needs no Azure credentials.

## License

[MIT](LICENSE)

---

Made by XELMES, Azure, DevOps and FinOps consulting · https://xelmes.com/en/
