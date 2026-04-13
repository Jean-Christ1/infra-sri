# -----------------------------------------------------------------------------
# Compute module
# Provisions Cloud Run service with VPC connector, secrets injection, and SA
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

resource "google_cloud_run_v2_service" "api" {
  name     = "${var.naming_prefix}-run-api"
  project  = var.project_id
  location = var.region
  ingress  = var.ingress

  template {
    service_account = var.service_account_email

    scaling {
      min_instance_count = var.min_instances
      max_instance_count = var.max_instances
    }

    vpc_access {
      connector = var.vpc_connector_id
      egress    = "PRIVATE_RANGES_ONLY"
    }

    timeout = "${var.timeout_seconds}s"

    containers {
      image = var.container_image

      resources {
        limits = {
          cpu    = var.cpu
          memory = var.memory
        }
      }

      dynamic "env" {
        for_each = var.environment_variables

        content {
          name  = env.key
          value = env.value
        }
      }

      dynamic "env" {
        for_each = var.secret_environment_variables

        content {
          name = env.key
          value_source {
            secret_key_ref {
              secret  = env.value.secret_id
              version = env.value.version
            }
          }
        }
      }
    }

    labels = var.labels
  }

  labels = var.labels
}

# ---------------------------------------------------------------------------
# Resource-level IAM: grant roles on this specific Cloud Run service
# ---------------------------------------------------------------------------

resource "google_cloud_run_v2_service_iam_member" "invokers" {
  for_each = var.invoker_service_account_emails

  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.api.name
  role     = "roles/run.invoker"
  member   = "serviceAccount:${each.value}"
}

resource "google_cloud_run_v2_service_iam_member" "admins" {
  for_each = var.admin_service_account_emails

  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.api.name
  role     = "roles/run.admin"
  member   = "serviceAccount:${each.value}"
}
