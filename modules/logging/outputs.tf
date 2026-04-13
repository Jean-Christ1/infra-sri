# -----------------------------------------------------------------------------
# Outputs for the logging module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "sink_name" {
  description = "Name of the logging sink"
  value       = google_logging_project_sink.app_logs.name
}

output "sink_writer_identity" {
  description = "Writer identity of the logging sink"
  value       = google_logging_project_sink.app_logs.writer_identity
}
