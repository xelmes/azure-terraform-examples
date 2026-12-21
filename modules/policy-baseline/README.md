# Policy baseline module

Assigns built-in Azure Policy definitions to a management group, a subscription or a resource group, so that the hub and spokes stay private:

- no public network access on Key Vault, Storage, SQL Database, Container Registry, App Service and PostgreSQL flexible server;
- resources only in the allowed regions;
- required tags on every resource.

## Usage

```hcl
module "policy_baseline" {
  source   = "../../modules/policy-baseline"
  scope_id = "/providers/Microsoft.Management/managementGroups/mg-landing-zones"
  effect   = "Audit" # switch to Deny once the report is clean

  allowed_locations = ["westeurope", "northeurope"]
  required_tags     = ["environment", "owner"]
}
```

## Main variables

| Name | Description | Default |
| --- | --- | --- |
| `scope_id` | Management group, subscription or resource group ID | required |
| `effect` | `Audit` or `Deny` | `Audit` |
| `public_access_policy_definition_ids` | Built-in GUIDs by service key, remove a key to skip a service | 6 services |
| `allowed_locations` | Allowed regions, empty to skip | `[]` |
| `required_tags` | Required tag names, empty to skip | `[]` |
| `not_scopes` | Child scopes left out | `[]` |

Outputs: `assignment_ids`.

## Built-in definitions used

| Key | Display name | GUID |
| --- | --- | --- |
| `kv` | Azure Key Vault should disable public network access | `405c5871-3e91-4644-8a63-58e19d68ff5b` |
| `st` | Storage accounts should disable public network access | `b2982f36-99f2-4db5-8eff-283140c09693` |
| `sql` | Public network access on Azure SQL Database should be disabled | `1b8ca024-1d5c-4dec-8995-b1a932b41780` |
| `acr` | Public network access should be disabled for Container registries | `0fdf0491-d080-4575-b627-ad0e843cba0f` |
| `app` | App Service apps should disable public network access | `1b5ef780-c53c-4a64-87f3-bb9c8c8094ba` |
| `psql` | Public network access should be disabled for PostgreSQL flexible servers | `5e1de0e3-42cb-4ebc-a86d-61d0c619ca48` |
| | Allowed locations | `e56962a6-4747-49cd-b67b-bf8b01975c4c` |
| | Require a tag on resources | `871b6d14-10aa-478d-b590-94f262ecfa99` |

## Things to know

- In `Audit` mode, assignments are created with enforcement off: nothing is blocked, the compliance report shows what would be.
- Start with `Audit`, fix the findings, then move to `Deny`. `Deny` blocks a deployment that turns public access on, including from the portal.
- `scope_id` must be known at plan time (a literal or a data source), because it picks the assignment resource type.
- The identity that runs Terraform needs `Resource Policy Contributor` (or Owner) on the scope.
- Allowed locations does not apply to resource groups or global resources. Require a tag does not apply to resource groups.
