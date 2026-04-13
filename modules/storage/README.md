# Storage Module

Provisions GCS buckets with lifecycle policies, uniform access control, and configurable storage classes for the SRI project.

## Usage

```hcl
module "storage" {
  source = "../../modules/storage"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = local.common_labels
}
```

## Variables

| Name          | Description                          | Type        | Default       | Required |
|---------------|--------------------------------------|-------------|---------------|----------|
| project_id    | GCP project ID                       | string      | -             | yes      |
| region        | GCP region                           | string      | -             | yes      |
| naming_prefix | Prefix for resource naming           | string      | -             | yes      |
| buckets       | Map of buckets with configuration    | map(object) | 3 SRI buckets | no       |
| force_destroy | Allow deletion of non-empty buckets  | bool        | false         | no       |
| labels        | Labels to apply                      | map(string) | {}            | no       |

## Outputs

| Name         | Description                       |
|--------------|-----------------------------------|
| bucket_names | Map of bucket keys to names       |
| bucket_urls  | Map of bucket keys to URLs        |
