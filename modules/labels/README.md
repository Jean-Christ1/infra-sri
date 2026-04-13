# Labels Module

Centralizes the GCP resource labeling convention for the SRI project, following the Manitou organizational standard.

## Purpose

This module generates a consistent set of labels for all GCP resources. It handles:

- Standard Manitou labels (domain, owner, region, lifecycle)
- Automatic region code conversion (e.g., `europe-west1` to `ew1`)
- Separation between `labels` and `user_labels` attributes based on GCP resource type

## Label Specification

| Label         | Source              | Example        | Description                         |
|---------------|---------------------|----------------|-------------------------------------|
| `environment` | `var.environment`   | `dev`          | Deployment environment              |
| `project`     | `var.project_name`  | `sri`          | Project identifier                  |
| `team`        | `var.team`          | `supply-chain` | Responsible team                    |
| `managed_by`  | Static              | `terraform`    | Infrastructure management tool      |
| `domain`      | `var.domain`        | `supply-chain` | Manitou business domain             |
| `owner`       | `var.owner`         | (configurable) | Resource owner from org directory   |
| `region`      | Derived from region | `ew1`          | Manitou region short code           |
| `lifecycle`   | `var.environment`   | `dev`          | Manitou lifecycle label             |

## GCP Resource Compatibility

| Resource Type                          | Label Attribute | Supported |
|----------------------------------------|-----------------|-----------|
| `google_storage_bucket`                | `labels`        | Yes       |
| `google_artifact_registry_repository`  | `labels`        | Yes       |
| `google_cloud_run_v2_service`          | `labels`        | Yes       |
| `google_secret_manager_secret`         | `labels`        | Yes       |
| `google_sql_database_instance`         | `user_labels`   | Yes       |
| `google_monitoring_alert_policy`       | `user_labels`   | Yes       |
| `google_monitoring_notification_channel` | `user_labels` | Yes       |
| `google_compute_network`               | N/A             | No        |
| `google_compute_subnetwork`            | N/A             | No        |
| `google_compute_firewall`              | N/A             | No        |
| `google_vpc_access_connector`          | N/A             | No        |
| `google_cloud_scheduler_job`           | N/A             | No        |
| `google_logging_project_sink`          | N/A             | No        |
| `google_project_service`               | N/A             | No        |
| `google_service_account`               | N/A             | No        |

## Usage

```hcl
module "labels" {
  source = "../../modules/labels"

  environment  = var.environment
  project_name = var.project_name
  team         = var.team
  owner        = var.owner
  region       = var.region
}

# For resources with top-level labels attribute
resource "google_storage_bucket" "example" {
  labels = module.labels.standard
}

# For resources with user_labels attribute
resource "google_sql_database_instance" "example" {
  settings {
    user_labels = module.labels.user_labels
  }
}
```

## Region Code Conversion

| GCP Region        | Short Code |
|-------------------|------------|
| `europe-west1`    | `ew1`      |
| `europe-west2`    | `ew2`      |
| `europe-west3`    | `ew3`      |
| `europe-north1`   | `en1`      |
| `europe-central2` | `ec2`      |
