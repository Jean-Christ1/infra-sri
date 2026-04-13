# -----------------------------------------------------------------------------
# IAM module
# Creates service accounts and assigns least-privilege roles
# Project-level IAM only for roles that cannot be granted at resource level
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

resource "google_service_account" "service_accounts" {
  for_each = var.service_accounts

  account_id   = "${var.naming_prefix}-sa-${each.key}"
  display_name = each.value.display_name
  description  = each.value.description
  project      = var.project_id
}

# ---------------------------------------------------------------------------
# Project-level IAM bindings
# Only for roles that CANNOT be granted at resource level:
# - roles/cloudsql.client (Cloud SQL Auth Proxy, project-scoped)
# - roles/aiplatform.user (Vertex AI, project-scoped)
# - roles/logging.logWriter (Cloud Logging, project-scoped)
# All other roles are granted at resource level in their respective modules.
# ---------------------------------------------------------------------------

locals {
  sa_project_role_pairs = flatten([
    for sa_key, sa_config in var.service_accounts : [
      for role in sa_config.project_roles : {
        sa_key = sa_key
        role   = role
      }
    ]
  ])
}

resource "google_project_iam_member" "project_roles" {
  for_each = {
    for pair in local.sa_project_role_pairs : "${pair.sa_key}-${pair.role}" => pair
  }

  project = var.project_id
  role    = each.value.role
  member  = "serviceAccount:${google_service_account.service_accounts[each.value.sa_key].email}"
}

# ---------------------------------------------------------------------------
# Service Account-level IAM bindings
# Grants iam.serviceAccountUser at the SA level (not project level)
# This allows the deploy SA to impersonate the app SA when deploying
# Cloud Run services, without granting project-wide impersonation.
# ---------------------------------------------------------------------------

resource "google_service_account_iam_member" "deploy_acts_as_app" {
  for_each = var.deploy_impersonation

  service_account_id = google_service_account.service_accounts[each.value.target_sa_key].name
  role               = "roles/iam.serviceAccountUser"
  member             = "serviceAccount:${google_service_account.service_accounts[each.value.actor_sa_key].email}"
}
