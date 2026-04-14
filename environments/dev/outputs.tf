# -----------------------------------------------------------------------------
# Outputs for the dev environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "cloud_run_service_name" {
  description = "Name of the Cloud Run service"
  value       = module.compute.service_name
}

output "cloud_run_uri" {
  description = "URI of the deployed Cloud Run service"
  value       = module.compute.service_uri
}

output "database_instance_name" {
  description = "Cloud SQL instance name"
  value       = module.database.instance_name
}

output "database_connection_name" {
  description = "Cloud SQL connection name for Auth Proxy"
  value       = module.database.instance_connection_name
}

output "database_private_ip" {
  description = "Private IP address of the Cloud SQL instance"
  value       = module.database.private_ip_address
}

output "artifact_registry_url" {
  description = "Docker registry URL for image pushes"
  value       = module.registry.repository_url
}

output "storage_bucket_names" {
  description = "Map of storage bucket keys to names"
  value       = module.storage.bucket_names
}

output "vpc_connector_id" {
  description = "ID of the Serverless VPC Access connector"
  value       = module.networking.connector_id
}
