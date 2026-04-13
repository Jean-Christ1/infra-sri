# -----------------------------------------------------------------------------
# Outputs for the registry module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "repository_id" {
  description = "ID of the Artifact Registry repository"
  value       = google_artifact_registry_repository.docker.repository_id
}

output "repository_name" {
  description = "Full resource name of the repository"
  value       = google_artifact_registry_repository.docker.name
}

output "repository_url" {
  description = "URL to access the Docker registry"
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.docker.repository_id}"
}
