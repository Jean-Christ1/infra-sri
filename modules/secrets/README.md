# Secrets Module

Creates Secret Manager entries for the SRI project. This module provisions the secret structure only — actual secret values must be populated manually or via CI/CD pipeline after provisioning.

## Usage

```hcl
module "secrets" {
  source = "../../modules/secrets"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = local.common_labels

  app_service_account_email = module.iam.service_account_emails["app"]
}
```

## Variables

| Name                      | Description                                          | Type        | Default     | Required |
|---------------------------|------------------------------------------------------|-------------|-------------|----------|
| project_id                | GCP project ID                                       | string      | -           | yes      |
| region                    | GCP region for secret replication                    | string      | -           | yes      |
| naming_prefix             | Prefix for resource naming                           | string      | -           | yes      |
| secrets                   | Map of secret identifiers to descriptions            | map(string) | 6 SRI keys  | no       |
| app_service_account_email | Email of the app SA that needs secret access         | string      | -           | yes      |
| labels                    | Labels to apply to resources                         | map(string) | {}          | no       |

## Outputs

| Name         | Description                                  |
|--------------|----------------------------------------------|
| secret_ids   | Map of secret keys to their Secret Manager IDs |
| secret_names | Map of secret keys to their full resource names |
