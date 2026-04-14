# -----------------------------------------------------------------------------
# Outputs for the networking module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "vpc_self_link" {
  description = "Self link of the Shared VPC network"
  value       = data.google_compute_network.shared_vpc.self_link
}

output "vpc_name" {
  description = "Name of the Shared VPC network"
  value       = data.google_compute_network.shared_vpc.name
}

output "vpc_id" {
  description = "ID of the Shared VPC network"
  value       = data.google_compute_network.shared_vpc.id
}

output "subnet_self_link" {
  description = "Self link of the Shared subnet"
  value       = data.google_compute_subnetwork.shared_subnet.self_link
}

output "subnet_name" {
  description = "Name of the Shared subnet"
  value       = data.google_compute_subnetwork.shared_subnet.name
}

output "connector_id" {
  description = "ID of the Serverless VPC Access connector"
  value       = google_vpc_access_connector.connector.id
}

output "connector_name" {
  description = "Name of the Serverless VPC Access connector"
  value       = google_vpc_access_connector.connector.name
}
