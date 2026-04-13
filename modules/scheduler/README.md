# Scheduler Module

Provisions a Cloud Scheduler job to trigger the daily SRI batch processing pipeline via authenticated HTTP POST to Cloud Run.

## Usage

```hcl
module "scheduler" {
  source = "../../modules/scheduler"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix

  target_uri                      = module.compute.service_uri
  scheduler_service_account_email = module.iam.service_account_emails["scheduler"]
}
```

## Variables

| Name                            | Description                          | Type   | Default        | Required |
|---------------------------------|--------------------------------------|--------|----------------|----------|
| project_id                      | GCP project ID                       | string | -              | yes      |
| region                          | GCP region                           | string | -              | yes      |
| naming_prefix                   | Prefix for resource naming           | string | -              | yes      |
| schedule                        | Cron schedule expression             | string | 0 2 * * *      | no       |
| time_zone                       | IANA time zone                       | string | Europe/Paris   | no       |
| target_uri                      | Cloud Run batch endpoint URI         | string | -              | yes      |
| scheduler_service_account_email | Scheduler SA email for OIDC auth     | string | -              | yes      |
| retry_count                     | Retry attempts on failure            | number | 3              | no       |
| min_backoff                     | Min backoff between retries          | string | 5s             | no       |
| max_backoff                     | Max backoff between retries          | string | 300s           | no       |
| attempt_deadline_seconds        | Deadline per attempt                 | number | 600            | no       |

## Outputs

| Name     | Description                        |
|----------|------------------------------------|
| job_name | Cloud Scheduler job name           |
| job_id   | Fully qualified job ID             |
