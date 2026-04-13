# Compute Module

Provisions a Cloud Run v2 service with VPC connector, secret injection from Secret Manager, dedicated service account, and configurable scaling.

## Usage

```hcl
module "compute" {
  source = "../../modules/compute"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = local.common_labels

  service_account_email = module.iam.service_account_emails["app"]
  vpc_connector_id      = module.networking.connector_id
  cpu                   = "2"
  memory                = "2Gi"
  timeout_seconds       = 900
}
```

## Variables

| Name                         | Description                               | Type        | Default                        | Required |
|------------------------------|-------------------------------------------|-------------|--------------------------------|----------|
| project_id                   | GCP project ID                            | string      | -                              | yes      |
| region                       | GCP region                                | string      | -                              | yes      |
| naming_prefix                | Prefix for resource naming                | string      | -                              | yes      |
| container_image              | Docker image URL                          | string      | hello container (placeholder)  | no       |
| service_account_email        | SA email for Cloud Run                    | string      | -                              | yes      |
| vpc_connector_id             | VPC Access connector ID                   | string      | -                              | yes      |
| cpu                          | CPU allocation                            | string      | 1                              | no       |
| memory                       | Memory allocation                         | string      | 512Mi                          | no       |
| min_instances                | Minimum instances (0 = scale-to-zero)     | number      | 0                              | no       |
| max_instances                | Maximum instances                         | number      | 3                              | no       |
| timeout_seconds              | Request timeout                           | number      | 300                            | no       |
| ingress                      | Ingress settings                          | string      | INTERNAL_ONLY                  | no       |
| environment_variables        | Non-sensitive env vars                    | map(string) | {}                             | no       |
| secret_environment_variables | Secret-backed env vars                    | map(object) | {}                             | no       |
| labels                       | Labels to apply                           | map(string) | {}                             | no       |

## Outputs

| Name         | Description                    |
|--------------|--------------------------------|
| service_name | Cloud Run service name         |
| service_uri  | Cloud Run service URI          |
| service_id   | Fully qualified service ID     |
