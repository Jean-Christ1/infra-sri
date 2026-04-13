# -----------------------------------------------------------------------------
# Input variables for the logging module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "naming_prefix" {
  description = "Prefix for resource naming (e.g., mtu-sri-dev)"
  type        = string
}

variable "archive_bucket_name" {
  description = "Name of the GCS bucket for log archival"
  type        = string
}

variable "log_filter" {
  description = "Cloud Logging filter expression for the sink"
  type        = string
  default     = "resource.type=\"cloud_run_revision\" AND severity>=INFO"
}
