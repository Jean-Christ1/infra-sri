# -----------------------------------------------------------------------------
# Secrets module
# Creates Secret Manager entries and their initial versions when a value is
# provided (e.g. the Cloud SQL password). Secrets whose values are not in
# var.secret_values (e.g. external API keys) remain empty and must be seeded
# out-of-band by the owning team via `gcloud secrets versions add`.
# Grants secretAccessor at the resource level to the application runtime SA.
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

resource "google_secret_manager_secret_version" "versions" {
  for_each = nonsensitive(toset(keys(var.secret_values)))

  secret      = google_secret_manager_secret.secrets[each.key].id
  secret_data = var.secret_values[each.key]
}

resource "google_secret_manager_secret_iam_member" "accessors" {
  for_each = var.secrets

  secret_id = google_secret_manager_secret.secrets[each.key].secret_id
  project   = var.project_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${var.app_service_account_email}"
}
