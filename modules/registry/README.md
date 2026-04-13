# Registry Module

Provisions an Artifact Registry Docker repository with optional cleanup policy to limit stored image versions.

## Usage

```hcl
module "registry" {
  source = "../../modules/registry"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = local.common_labels
}
```

## Variables

| Name                  | Description                              | Type        | Default | Required |
|-----------------------|------------------------------------------|-------------|---------|----------|
| project_id            | GCP project ID                           | string      | -       | yes      |
| region                | GCP region                               | string      | -       | yes      |
| naming_prefix         | Prefix for resource naming               | string      | -       | yes      |
| enable_cleanup_policy | Enable image cleanup policy              | bool        | true    | no       |
| cleanup_keep_count    | Number of recent images to keep          | number      | 10      | no       |
| labels                | Labels to apply                          | map(string) | {}      | no       |

## Outputs

| Name            | Description                        |
|-----------------|------------------------------------|
| repository_id   | Artifact Registry repository ID    |
| repository_name | Full resource name                 |
| repository_url  | Docker registry URL                |
