# -----------------------------------------------------------------------------
# Outputs for the API activation module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "enabled_apis" {
  description = "List of APIs that have been enabled"
  value       = [for api in google_project_service.apis : api.service]
}
