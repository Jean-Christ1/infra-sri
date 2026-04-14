# -----------------------------------------------------------------------------
# Outputs for the IAM module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "service_account_emails" {
  description = "Map of SA keys to email addresses (passthrough from admin-provisioned SAs)"
  value = {
    for key, sa in data.google_service_account.service_accounts : key => sa.email
  }
}

output "service_account_names" {
  description = "Map of SA keys to fully-qualified resource names (projects/.../serviceAccounts/...)"
  value = {
    for key, sa in data.google_service_account.service_accounts : key => sa.name
  }
}
