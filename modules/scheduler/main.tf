# -----------------------------------------------------------------------------
# Scheduler module
# Provisions Cloud Scheduler job with OIDC authentication and retry policy
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

resource "google_cloud_scheduler_job" "batch" {
  name        = "${var.naming_prefix}-sch-batch"
  project     = var.project_id
  region      = var.region
  description = "Daily batch trigger for SRI risk scoring pipeline"
  schedule    = var.schedule
  time_zone   = var.time_zone

  http_target {
    http_method = "POST"
    uri         = var.target_uri

    oidc_token {
      service_account_email = var.scheduler_service_account_email
      audience              = var.target_uri
    }
  }

  retry_config {
    retry_count          = var.retry_count
    min_backoff_duration = var.min_backoff
    max_backoff_duration = var.max_backoff
    max_doublings        = 3
  }

  attempt_deadline = "${var.attempt_deadline_seconds}s"
}
