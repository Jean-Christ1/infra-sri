# -----------------------------------------------------------------------------
# Outputs for the bootstrap configuration
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "state_bucket_names" {
  description = "Names of the created state buckets per environment"
  value = {
    for env, bucket in google_storage_bucket.tfstate : env => bucket.name
  }
}

output "state_bucket_urls" {
  description = "URLs of the created state buckets per environment"
  value = {
    for env, bucket in google_storage_bucket.tfstate : env => bucket.url
  }
}

output "iam_api_enabled" {
  description = "Projects where IAM API has been enabled"
  value       = [for svc in google_project_service.iam_api : svc.project]
}
