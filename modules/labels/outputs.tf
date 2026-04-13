# -----------------------------------------------------------------------------
# Outputs for the labels module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "standard" {
  description = "Standard label set for resources with top-level labels attribute (storage, registry, compute, secrets)"
  value       = local.all_labels
}

output "user_labels" {
  description = "Label set for resources using user_labels attribute (Cloud SQL, monitoring)"
  value       = local.all_labels
}

output "default_labels" {
  description = "Label set for use in provider default_labels block"
  value       = local.all_labels
}
