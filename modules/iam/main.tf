# -----------------------------------------------------------------------------
# IAM module
# References service accounts provisioned by the Manitou platform admin.
# This module does NOT create service accounts, and does NOT bind project-level
# roles: both are the admin's responsibility. Resource-level bindings are
# handled inside each downstream module (storage, registry, compute, ...).
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

data "google_service_account" "service_accounts" {
  for_each = var.service_account_emails

  account_id = each.value
  project    = var.project_id
}
