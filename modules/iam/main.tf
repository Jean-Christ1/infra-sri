# -----------------------------------------------------------------------------
# IAM module
# Creates service accounts and assigns least-privilege roles
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

resource "google_service_account" "service_accounts" {
  for_each = var.service_accounts

  account_id   = "${var.naming_prefix}-sa-${each.key}"
  display_name = each.value.display_name
  description  = each.value.description
  project      = var.project_id
}

locals {
  sa_role_pairs = flatten([
    for sa_key, sa_config in var.service_accounts : [
      for role in sa_config.roles : {
        sa_key = sa_key
        role   = role
      }
    ]
  ])
}

resource "google_project_iam_member" "role_bindings" {
  for_each = {
    for pair in local.sa_role_pairs : "${pair.sa_key}-${pair.role}" => pair
  }

  project = var.project_id
  role    = each.value.role
  member  = "serviceAccount:${google_service_account.service_accounts[each.value.sa_key].email}"
}
