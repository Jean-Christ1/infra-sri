# Monitoring Module

Provisions Cloud Monitoring alert policies and notification channels for the SRI project. Monitors Cloud Run error rates and Cloud SQL CPU utilization.

## Usage

```hcl
module "monitoring" {
  source = "../../modules/monitoring"

  project_id    = var.project_id
  naming_prefix = local.naming_prefix

  notification_emails = ["alerts@example.com"]
  alerts_enabled      = true
}
```

## Variables

| Name                      | Description                          | Type         | Default | Required |
|---------------------------|--------------------------------------|--------------|---------|----------|
| project_id                | GCP project ID                       | string       | -       | yes      |
| naming_prefix             | Prefix for resource naming           | string       | -       | yes      |
| notification_emails       | Email addresses for alerts           | list(string) | []      | no       |
| alerts_enabled            | Enable/disable alert policies        | bool         | true    | no       |
| error_rate_threshold      | Cloud Run 5xx threshold              | number       | 5       | no       |
| cpu_utilization_threshold | Cloud SQL CPU threshold (0.0-1.0)    | number       | 0.8     | no       |

## Outputs

| Name                     | Description                        |
|--------------------------|------------------------------------|
| notification_channel_ids | IDs of notification channels       |
| alert_policy_names       | Names of alert policies            |
