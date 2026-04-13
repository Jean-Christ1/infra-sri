# -----------------------------------------------------------------------------
# Input variables for the bootstrap configuration
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "region" {
  description = "GCP region for the state buckets"
  type        = string
  default     = "europe-west1"

  validation {
    condition     = can(regex("^europe-", var.region))
    error_message = "Region must be in Europe for GDPR compliance."
  }
}

variable "state_buckets" {
  description = "Map of state buckets to create per environment"
  type = map(object({
    name       = string
    project_id = string
  }))
}

variable "project_ids" {
  description = "List of unique GCP project IDs where IAM API must be enabled"
  type        = list(string)
}
