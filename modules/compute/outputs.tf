# -----------------------------------------------------------------------------
# Outputs for the compute module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "service_name" {
  description = "Name of the Cloud Run service"
  value       = google_cloud_run_v2_service.api.name
}

output "service_uri" {
  description = "URI of the Cloud Run service"
  value       = google_cloud_run_v2_service.api.uri
}

output "service_id" {
  description = "Fully qualified ID of the Cloud Run service"
  value       = google_cloud_run_v2_service.api.id
}
