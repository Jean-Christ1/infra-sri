# Networking Module

## Purpose
Consumes the Shared VPC provisioned by the Manitou platform admin in the host
project. This module does NOT create the VPC, the subnet, or the firewalls:
those live in the host project and are managed by the admin.

The only resource created here is the **Serverless VPC Access connector** in
the service project. The connector is required by Cloud Run to reach private
resources (Cloud SQL, internal endpoints) through the Shared VPC.

## Usage

```hcl
module "networking" {
  source = "../../modules/networking"

  project_id                 = var.project_id
  region                     = var.region
  naming_prefix              = local.naming_prefix
  shared_vpc_host_project_id = "man-host-project-non--3e952e05"
  shared_vpc_name            = "shared-vpc-np"
  shared_subnet_name         = "shared-subnet-sri-np"
  connector_cidr             = "10.8.0.0/28"
}
```

## Inputs

| Name | Type | Description |
|------|------|-------------|
| `project_id` | `string` | GCP service project ID (where the connector is created) |
| `region` | `string` | Region for the connector and subnet lookup |
| `naming_prefix` | `string` | Prefix for resource naming |
| `shared_vpc_host_project_id` | `string` | GCP project ID of the Shared VPC host |
| `shared_vpc_name` | `string` | Name of the Shared VPC network in the host project |
| `shared_subnet_name` | `string` | Name of the Shared subnet consumed by this service project |
| `connector_cidr` | `string` | /28 CIDR for the connector (coordinated with admin) |
| `connector_min_instances` | `number` | Min connector instances (default: 2) |
| `connector_max_instances` | `number` | Max connector instances (default: 3) |
| `labels` | `map(string)` | Informational labels |

## Outputs

| Name | Description |
|------|-------------|
| `vpc_self_link` | Self link of the Shared VPC (from host project) |
| `vpc_name` | Name of the Shared VPC |
| `vpc_id` | ID of the Shared VPC |
| `subnet_self_link` | Self link of the Shared subnet |
| `subnet_name` | Name of the Shared subnet |
| `connector_id` | ID of the Serverless VPC Access connector |
| `connector_name` | Name of the Serverless VPC Access connector |

## Dependencies on the admin (host project)

Before this module can run successfully, the admin must:
1. Create the Shared VPC and subnet in the host project.
2. Attach this service project as a Shared VPC service project.
3. Grant `roles/compute.networkUser` on the subnet to the CI/CD SA
   (`sa-man-{np,p}-ado-devops`) and to the runtime SA (`sa-man-{np,p}-run-ops`).
4. Configure **Private Services Access (PSA)** on the Shared VPC so Cloud SQL
   can allocate a private IP. PSA is created once per VPC:
   - `google_compute_global_address` with purpose `VPC_PEERING`
   - `google_service_networking_connection` on `servicenetworking.googleapis.com`

   This is outside the scope of this module. Confirm with the admin before the
   first Cloud SQL apply.

## Author
Armand Amoussou (GitLab: `Armand_isds2021`)
