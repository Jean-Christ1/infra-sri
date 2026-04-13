# Networking Module

Provisions networking resources for the SRI project: VPC (optional), subnet, Serverless VPC Access connector, and firewall rules.

The module supports both creating a new VPC and using an existing one (to integrate with the client's landing zone).

## Usage

```hcl
module "networking" {
  source = "../../modules/networking"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix

  create_vpc     = true
  subnet_cidr    = "10.0.1.0/24"
  connector_cidr = "10.8.0.0/28"
}
```

## Variables

| Name                   | Description                                              | Type        | Default        | Required |
|------------------------|----------------------------------------------------------|-------------|----------------|----------|
| project_id             | GCP project ID                                           | string      | -              | yes      |
| region                 | GCP region for networking resources                      | string      | -              | yes      |
| naming_prefix          | Prefix for resource naming                               | string      | -              | yes      |
| create_vpc             | Whether to create a new VPC or use an existing one       | bool        | true           | no       |
| existing_vpc_self_link | Self link of existing VPC (if create_vpc is false)       | string      | ""             | no       |
| existing_vpc_name      | Name of existing VPC (if create_vpc is false)            | string      | ""             | no       |
| subnet_cidr            | CIDR range for the SRI subnet                            | string      | 10.0.1.0/24    | no       |
| connector_cidr         | CIDR range for the VPC Access connector (/28 required)   | string      | 10.8.0.0/28    | no       |
| connector_min_instances| Minimum VPC connector instances                          | number      | 2              | no       |
| connector_max_instances| Maximum VPC connector instances                          | number      | 3              | no       |
| labels                 | Labels to apply to resources                             | map(string) | {}             | no       |

## Outputs

| Name            | Description                                   |
|-----------------|-----------------------------------------------|
| vpc_self_link   | Self link of the VPC network                  |
| vpc_name        | Name of the VPC network                       |
| subnet_self_link| Self link of the SRI subnet                   |
| subnet_name     | Name of the SRI subnet                        |
| connector_id    | ID of the Serverless VPC Access connector     |
| connector_name  | Name of the Serverless VPC Access connector   |
