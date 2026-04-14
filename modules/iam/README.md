# IAM Module

## Purpose
Reference Service Accounts provisioned by the Manitou platform admin. This module
does NOT create Service Accounts and does NOT bind project-level roles. Both
are the admin's responsibility.

Resource-level bindings (e.g. `roles/storage.objectViewer` on a bucket,
`roles/run.invoker` on a Cloud Run service) are granted inside the downstream
modules that own the target resource.

## Usage

```hcl
module "iam" {
  source = "../../modules/iam"

  project_id = var.project_id
  service_account_emails = {
    runtime = var.runtime_sa_email
    cicd    = var.cicd_sa_email
  }
}
```

## Inputs

| Name | Type | Description |
|------|------|-------------|
| `project_id` | `string` | GCP project ID hosting the SAs |
| `service_account_emails` | `map(string)` | Logical key to SA email address |

## Outputs

| Name | Description |
|------|-------------|
| `service_account_emails` | Map of SA keys to email addresses |
| `service_account_names` | Map of SA keys to fully-qualified resource names |

## Design Notes
- Uses `data "google_service_account"` to fail fast if an expected SA does not
  exist in the target project.
- Project-level IAM is intentionally out of scope. If a role is missing for
  deployment, request it from the Manitou platform admin.

## Author
Armand Amoussou (GitLab: `Armand_isds2021`)
