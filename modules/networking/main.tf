# -----------------------------------------------------------------------------
# Networking module
# Provisions VPC (optional), subnet, Serverless VPC Access connector, and
# firewall rules for the SRI project
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

resource "google_compute_network" "vpc" {
  for_each = var.create_vpc ? toset(["this"]) : toset([])

  name                    = "${var.naming_prefix}-vpc"
  project                 = var.project_id
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

locals {
  vpc_self_link = var.create_vpc ? google_compute_network.vpc["this"].self_link : var.existing_vpc_self_link
  vpc_name      = var.create_vpc ? google_compute_network.vpc["this"].name : var.existing_vpc_name
}

resource "google_compute_subnetwork" "subnet" {
  name                     = "${var.naming_prefix}-subnet"
  project                  = var.project_id
  region                   = var.region
  network                  = local.vpc_self_link
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true

  log_config {
    aggregation_interval = "INTERVAL_5_SEC"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
  }
}

resource "google_vpc_access_connector" "connector" {
  name          = "${var.naming_prefix}-vpcconn"
  project       = var.project_id
  region        = var.region
  ip_cidr_range = var.connector_cidr
  network       = local.vpc_name

  min_instances = var.connector_min_instances
  max_instances = var.connector_max_instances

  depends_on = [google_compute_subnetwork.subnet]
}

resource "google_compute_firewall" "allow_internal" {
  name    = "${var.naming_prefix}-fw-allow-internal"
  project = var.project_id
  network = local.vpc_self_link

  direction = "INGRESS"
  priority  = 1000

  allow {
    protocol = "tcp"
    ports    = ["5432"]
  }

  source_ranges = [var.connector_cidr, var.subnet_cidr]
  target_tags   = ["${var.naming_prefix}-sql"]

  description = "Allow PostgreSQL traffic from VPC connector and subnet to Cloud SQL"
}

resource "google_compute_firewall" "deny_all_ingress" {
  name    = "${var.naming_prefix}-fw-deny-all"
  project = var.project_id
  network = local.vpc_self_link

  direction = "INGRESS"
  priority  = 65534

  deny {
    protocol = "all"
  }

  source_ranges = ["0.0.0.0/0"]

  description = "Default deny all ingress traffic"
}
