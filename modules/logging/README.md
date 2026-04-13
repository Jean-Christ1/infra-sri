# Logging Module

Provisions a Cloud Logging sink to archive SRI application logs to a GCS bucket for long-term retention.

## Usage

```hcl
module "logging" {
  source = "../../modules/logging"

  project_id          = var.project_id
  naming_prefix       = local.naming_prefix
  archive_bucket_name = module.storage.bucket_names["logs-archive"]
}
```

## Variables

| Name                | Description                           | Type   | Default                    | Required |
|---------------------|---------------------------------------|--------|----------------------------|----------|
| project_id          | GCP project ID                        | string | -                          | yes      |
| naming_prefix       | Prefix for resource naming            | string | -                          | yes      |
| archive_bucket_name | GCS bucket name for log archival      | string | -                          | yes      |
| log_filter          | Cloud Logging filter expression       | string | Cloud Run INFO+ logs       | no       |

## Outputs

| Name                 | Description                    |
|----------------------|--------------------------------|
| sink_name            | Logging sink name              |
| sink_writer_identity | Writer identity of the sink    |
