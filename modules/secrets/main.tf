# -----------------------------------------------------------------------------
# Secrets module
# Creates Secret Manager entries (structure only, no secret values)
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

resource "google_secret_manager_secret" "secrets" {
  for_each = var.secrets

  secret_id = "${var.naming_prefix}-${each.key}"
  project   = var.project_id

  labels = var.labels

  replication {
    user_managed {
      replicas {
        location = var.region
      }
    }
  }
}

resource "google_secret_manager_secret_iam_member" "accessors" {
  for_each = var.secrets

  secret_id = google_secret_manager_secret.secrets[each.key].secret_id
  project   = var.project_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${var.app_service_account_email}"
}
