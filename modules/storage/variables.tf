# -----------------------------------------------------------------------------
# Input variables for the storage module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region for bucket location"
  type        = string
}

variable "naming_prefix" {
  description = "Prefix for resource naming (e.g., mtu-sri-dev)"
  type        = string
}

variable "buckets" {
  description = "Map of buckets to create with their configuration"
  type = map(object({
    storage_class  = string
    retention_days = optional(number)
    versioning     = optional(bool, false)
  }))
  default = {
    "data-raw" = {
      storage_class  = "STANDARD"
      retention_days = 90
      versioning     = false
    }
    "artifacts" = {
      storage_class  = "STANDARD"
      retention_days = 30
      versioning     = false
    }
    "logs-archive" = {
      storage_class  = "NEARLINE"
      retention_days = 365
      versioning     = false
    }
  }
}

variable "force_destroy" {
  description = "Allow bucket deletion even if not empty (use false in production)"
  type        = bool
  default     = false
}

variable "labels" {
  description = "Labels to apply to storage resources"
  type        = map(string)
  default     = {}
}

variable "viewer_service_account_emails" {
  description = "Map of service account emails to grant storage.objectViewer on all buckets"
  type        = map(string)
  default     = {}
}
