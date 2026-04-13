# -----------------------------------------------------------------------------
# Outputs for the networking module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "vpc_self_link" {
  description = "Self link of the VPC network"
  value       = local.vpc_self_link
}

output "vpc_name" {
  description = "Name of the VPC network"
  value       = local.vpc_name
}

output "subnet_self_link" {
  description = "Self link of the SRI subnet"
  value       = google_compute_subnetwork.subnet.self_link
}

output "subnet_name" {
  description = "Name of the SRI subnet"
  value       = google_compute_subnetwork.subnet.name
}

output "connector_id" {
  description = "ID of the Serverless VPC Access connector"
  value       = google_vpc_access_connector.connector.id
}

output "connector_name" {
  description = "Name of the Serverless VPC Access connector"
  value       = google_vpc_access_connector.connector.name
}
