# -----------------------------------------------------------------------------
# Registry module
# Provisions Artifact Registry with cleanup policy
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

resource "google_artifact_registry_repository" "docker" {
  repository_id = "${var.naming_prefix}-ar-docker"
  project       = var.project_id
  location      = var.region
  format        = "DOCKER"
  description   = "Docker container registry for the SRI application"

  labels = var.labels

  dynamic "cleanup_policies" {
    for_each = var.enable_cleanup_policy ? [1] : []

    content {
      id     = "keep-recent"
      action = "KEEP"

      most_recent_versions {
        keep_count = var.cleanup_keep_count
      }
    }
  }
}

# ---------------------------------------------------------------------------
# Resource-level IAM: grant writer access on this specific repository
# ---------------------------------------------------------------------------

resource "google_artifact_registry_repository_iam_member" "writers" {
  for_each = var.writer_service_account_emails

  project    = var.project_id
  location   = var.region
  repository = google_artifact_registry_repository.docker.repository_id
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${each.value}"
}
