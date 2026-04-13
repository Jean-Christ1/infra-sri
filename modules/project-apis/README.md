# Project APIs Module

Activates required GCP APIs on the target project. This module must be applied before any other module, as all GCP resources depend on their respective APIs being enabled.

## Usage

```hcl
module "project_apis" {
  source = "../../modules/project-apis"

  project_id = var.project_id
  api_list   = [
    "run.googleapis.com",
    "sqladmin.googleapis.com",
    "secretmanager.googleapis.com",
  ]
}
```

## Variables

| Name               | Description                                      | Type         | Default | Required |
|--------------------|--------------------------------------------------|--------------|---------|----------|
| project_id         | GCP project ID where APIs will be enabled        | string       | -       | yes      |
| api_list           | List of GCP API identifiers to activate          | list(string) | -       | yes      |
| disable_on_destroy | Whether to disable APIs when resource is destroyed | bool       | false   | no       |

## Outputs

| Name         | Description                          |
|--------------|--------------------------------------|
| enabled_apis | List of APIs that have been enabled  |
