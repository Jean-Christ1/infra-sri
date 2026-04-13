# -----------------------------------------------------------------------------
# Input variables for the monitoring module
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

variable "notification_emails" {
  description = "List of email addresses for alert notifications"
  type        = list(string)
  default     = []
}

variable "labels" {
  description = "Labels to apply to monitoring resources (user_labels attribute)"
  type        = map(string)
  default     = {}
}

variable "alerts_enabled" {
  description = "Whether alert policies are enabled"
  type        = bool
  default     = true
}

variable "error_rate_threshold" {
  description = "Cloud Run 5xx error rate threshold for alerting"
  type        = number
  default     = 5
}

variable "cpu_utilization_threshold" {
  description = "Cloud SQL CPU utilization threshold (0.0 to 1.0)"
  type        = number
  default     = 0.8

  validation {
    condition     = var.cpu_utilization_threshold >= 0 && var.cpu_utilization_threshold <= 1
    error_message = "CPU utilization threshold must be between 0.0 and 1.0."
  }
}
