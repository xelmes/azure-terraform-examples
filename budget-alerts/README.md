# Subscription budget with cost alerts

A monthly budget on an Azure subscription, with e-mail alerts before the bill gets out of hand.

## Why

Azure does not stop spending when you cross a number. A budget with alerts is the simplest safety net you can add to a subscription:

- **Actual spend alerts** fire when the month to date cost crosses a percentage of the budget (by default 80% and 100%).
- **Forecasted spend alerts** fire when Azure predicts the month will end above a percentage of the budget (by default 100%).
- **Action group** delivers the alerts by e-mail. You can add other receivers (Teams webhook, SMS, Logic App) to the same action group later.

Budgets only alert. They do not stop or shut down resources.

## Usage

```sh
cp terraform.tfvars.example terraform.tfvars   # set the amount, start date and e-mails
terraform init
terraform apply
```

The budget applies to the subscription your provider is configured for (`ARM_SUBSCRIPTION_ID`). The identity that runs Terraform needs a role that can manage budgets on that subscription, such as `Cost Management Contributor` or `Contributor`.

`start_date` must be the first day of a month. Cost data in Azure is refreshed with a delay, so alerts are not real time.

## Inputs

| Name | Description | Default |
| --- | --- | --- |
| `resource_group_name` | Resource group created for the action group | required |
| `budget_amount` | Monthly amount, in the billing currency | required |
| `start_date` | First day of a month, for example `2027-01-01T00:00:00Z` | required |
| `alert_emails` | E-mail addresses that receive the alerts | required |
| `budget_name` | Budget name | `budget-monthly` |
| `actual_thresholds` | Percentages for actual spend alerts | `[80, 100]` |
| `forecasted_thresholds` | Percentages for forecasted spend alerts | `[100]` |
| `location` | Region of the resource group | `westeurope` |
| `tags` | Tags on the resource group and action group | `{}` |

## Outputs

`budget_id`, `action_group_id`.

## Read more

How budgets and cost alerts fit into a FinOps routine: https://xelmes.com/en/articles/azure-budgets-cost-alerts/
