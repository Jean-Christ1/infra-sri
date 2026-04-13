# -----------------------------------------------------------------------------
# Outputs for the scheduler module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "job_name" {
  description = "Name of the Cloud Scheduler job"
  value       = google_cloud_scheduler_job.batch.name
}

output "job_id" {
  description = "Fully qualified ID of the Cloud Scheduler job"
  value       = google_cloud_scheduler_job.batch.id
}
