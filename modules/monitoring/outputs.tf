# -----------------------------------------------------------------------------
# Outputs for the monitoring module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "notification_channel_ids" {
  description = "IDs of the notification channels created"
  value = [
    for ch in google_monitoring_notification_channel.email : ch.name
  ]
}

output "alert_policy_names" {
  description = "Names of the alert policies created"
  value = [
    google_monitoring_alert_policy.cloud_run_error_rate.name,
    google_monitoring_alert_policy.cloud_sql_cpu.name,
  ]
}
