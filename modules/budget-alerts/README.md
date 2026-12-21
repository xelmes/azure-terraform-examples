# Budget alerts module

A budget on a subscription or a resource group, with alerts on actual and forecasted spend, sent by e-mail and/or webhook through an action group.

## Usage

```hcl
data "azurerm_subscription" "current" {}

module "budget" {
  source              = "../../modules/budget-alerts"
  name                = "budget-shop-prod-euw-001"
  resource_group_name = "rg-hub-prod-euw-001"

  scope_id   = data.azurerm_subscription.current.id
  amount     = 1000
  start_date = "2027-01-01T00:00:00Z"

  actual_thresholds     = [80, 100]
  forecasted_thresholds = [100]

  alert_emails = ["finops@example.com"]
}
```

For a resource group budget, set `scope_type = "resource_group"` and pass the resource group ID in `scope_id`.

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `name` | Budget name, the action group is `ag-<name>` | required |
| `resource_group_name` | Resource group of the action group | required |
| `scope_type` | `subscription` or `resource_group` | `"subscription"` |
| `scope_id` | Subscription ID or resource group ID | required |
| `amount` | Amount per period, in the billing currency | required |
| `start_date` | First day of a month, for example `2027-01-01T00:00:00Z` | required |
| `time_grain` | `Monthly`, `Quarterly` or `Annually` | `Monthly` |
| `end_date` | Optional end date | `null` |
| `actual_thresholds` | Percentages for actual spend alerts | `[80, 100]` |
| `forecasted_thresholds` | Percentages for forecasted spend alerts | `[100]` |
| `alert_emails` | E-mail receivers | `[]` |
| `webhook_urls` | Webhook receivers (sensitive) | `[]` |

At least one e-mail or webhook is required. Azure allows 5 notifications per budget, actual and forecasted together.

Outputs: `id`, `name`, `action_group_id`.

## Things to know

- Budgets only alert. They do not stop or shut down resources.
- Cost data is refreshed with a delay, so alerts are not real time.
- The identity that runs Terraform needs a role that can manage budgets on the scope, such as `Cost Management Contributor`.

How budgets and cost alerts fit into a FinOps routine: https://xelmes.com/en/articles/azure-budgets-cost-alerts/
