# -----------------------------------------------------------------------------
# Logging module
# Provisions log sinks, filters, and archival to GCS
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

resource "google_logging_project_sink" "app_logs" {
  name    = "${var.naming_prefix}-sink-app"
  project = var.project_id

  destination = "storage.googleapis.com/${var.archive_bucket_name}"

  filter = var.log_filter

  unique_writer_identity = true
}

resource "google_storage_bucket_iam_member" "sink_writer" {
  bucket = var.archive_bucket_name
  role   = "roles/storage.objectCreator"
  member = google_logging_project_sink.app_logs.writer_identity
}
