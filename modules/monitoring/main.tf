# -----------------------------------------------------------------------------
# Monitoring module
# Provisions dashboards, alert policies, and notification channels
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

resource "google_monitoring_notification_channel" "email" {
  for_each = toset(var.notification_emails)

  display_name = "SRI Alert - ${each.value}"
  project      = var.project_id
  type         = "email"

  labels = {
    email_address = each.value
  }
}

resource "google_monitoring_alert_policy" "cloud_run_error_rate" {
  display_name = "${var.naming_prefix} - Cloud Run High Error Rate"
  project      = var.project_id
  combiner     = "OR"
  user_labels  = var.labels

  conditions {
    display_name = "Cloud Run 5xx error rate exceeds threshold"

    condition_threshold {
      filter          = "resource.type = \"cloud_run_revision\" AND metric.type = \"run.googleapis.com/request_count\" AND metric.labels.response_code_class = \"5xx\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.error_rate_threshold

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_RATE"
      }
    }
  }

  notification_channels = [
    for ch in google_monitoring_notification_channel.email : ch.name
  ]

  alert_strategy {
    auto_close = "1800s"
  }

  enabled = var.alerts_enabled
}

resource "google_monitoring_alert_policy" "cloud_sql_cpu" {
  display_name = "${var.naming_prefix} - Cloud SQL High CPU"
  project      = var.project_id
  combiner     = "OR"
  user_labels  = var.labels

  conditions {
    display_name = "Cloud SQL CPU utilization exceeds threshold"

    condition_threshold {
      filter          = "resource.type = \"cloudsql_database\" AND metric.type = \"cloudsql.googleapis.com/database/cpu/utilization\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.cpu_utilization_threshold

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }

  notification_channels = [
    for ch in google_monitoring_notification_channel.email : ch.name
  ]

  alert_strategy {
    auto_close = "1800s"
  }

  enabled = var.alerts_enabled
}
