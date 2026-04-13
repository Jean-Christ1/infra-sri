# -----------------------------------------------------------------------------
# Input variables for the scheduler module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region for Cloud Scheduler"
  type        = string
}

variable "naming_prefix" {
  description = "Prefix for resource naming (e.g., mtu-sri-dev)"
  type        = string
}

variable "schedule" {
  description = "Cron schedule expression (e.g., '0 2 * * *' for daily at 02:00)"
  type        = string
  default     = "0 2 * * *"
}

variable "time_zone" {
  description = "IANA time zone for the schedule"
  type        = string
  default     = "Europe/Paris"
}

variable "target_uri" {
  description = "HTTP URI of the Cloud Run batch endpoint"
  type        = string
}

variable "scheduler_service_account_email" {
  description = "Email of the scheduler service account for OIDC authentication"
  type        = string
}

variable "retry_count" {
  description = "Number of retry attempts on failure"
  type        = number
  default     = 3
}

variable "min_backoff" {
  description = "Minimum backoff duration between retries"
  type        = string
  default     = "5s"
}

variable "max_backoff" {
  description = "Maximum backoff duration between retries"
  type        = string
  default     = "300s"
}

variable "attempt_deadline_seconds" {
  description = "Deadline in seconds for each attempt"
  type        = number
  default     = 600
}
