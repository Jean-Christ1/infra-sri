# -----------------------------------------------------------------------------
# Networking module
# Consumes the Shared VPC + subnet provisioned by the Manitou platform admin
# in the host project. Firewalls and VPC/subnet creation are NOT in scope:
# they are managed by the admin in the host project.
#
# This module only creates the Serverless VPC Access connector inside the
# service project, which is required by Cloud Run to reach private resources
# (Cloud SQL, internal endpoints) through the Shared VPC.
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

data "google_compute_network" "shared_vpc" {
  name    = var.shared_vpc_name
  project = var.shared_vpc_host_project_id
}

data "google_compute_subnetwork" "shared_subnet" {
  name    = var.shared_subnet_name
  region  = var.region
  project = var.shared_vpc_host_project_id
}

resource "google_vpc_access_connector" "connector" {
  name    = "${var.naming_prefix}-vpcconn"
  project = var.project_id
  region  = var.region

  ip_cidr_range = var.connector_cidr
  network       = data.google_compute_network.shared_vpc.name

  min_instances = var.connector_min_instances
  max_instances = var.connector_max_instances
}
