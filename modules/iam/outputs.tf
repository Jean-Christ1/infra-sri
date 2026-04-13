# -----------------------------------------------------------------------------
# Outputs for the IAM module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "service_account_emails" {
  description = "Map of service account keys to their email addresses"
  value = {
    for key, sa in google_service_account.service_accounts : key => sa.email
  }
}

output "service_account_ids" {
  description = "Map of service account keys to their unique IDs"
  value = {
    for key, sa in google_service_account.service_accounts : key => sa.id
  }
}
