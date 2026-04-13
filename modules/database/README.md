# Database Module

Provisions a Cloud SQL for PostgreSQL instance with private IP connectivity, automated backups, query insights, and deletion protection.

## Usage

```hcl
module "database" {
  source = "../../modules/database"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = local.common_labels

  vpc_self_link       = module.networking.vpc_self_link
  tier                = "db-custom-2-7680"
  deletion_protection = true
}
```

## Variables

| Name                   | Description                                    | Type   | Default            | Required |
|------------------------|------------------------------------------------|--------|--------------------|----------|
| project_id             | GCP project ID                                 | string | -                  | yes      |
| region                 | GCP region                                     | string | -                  | yes      |
| naming_prefix          | Prefix for resource naming                     | string | -                  | yes      |
| database_version       | PostgreSQL version                             | string | POSTGRES_15        | no       |
| tier                   | Machine type tier                              | string | db-custom-2-7680   | no       |
| availability_type      | ZONAL or REGIONAL                              | string | ZONAL              | no       |
| disk_size_gb           | Initial disk size in GB                        | number | 20                 | no       |
| vpc_self_link          | VPC self link for private IP                   | string | -                  | yes      |
| deletion_protection    | Enable deletion protection                     | bool   | true               | no       |
| backup_retention_days  | Days to retain backups                         | number | 7                  | no       |
| point_in_time_recovery | Enable PITR                                    | bool   | true               | no       |
| max_connections        | Max DB connections                             | number | 100                | no       |
| db_user                | Application DB username                        | string | sri_app            | no       |
| db_password            | Application DB password (sensitive)            | string | -                  | no       |
| labels                 | Labels to apply                                | map    | {}                 | no       |

## Outputs

| Name                     | Description                             |
|--------------------------|-----------------------------------------|
| instance_name            | Cloud SQL instance name                 |
| instance_connection_name | Connection name for Auth Proxy          |
| private_ip_address       | Private IP of the instance              |
| database_name            | Application database name               |
