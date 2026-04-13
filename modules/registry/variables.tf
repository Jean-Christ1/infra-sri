# -----------------------------------------------------------------------------
# Input variables for the registry module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region for the registry"
  type        = string
}

variable "naming_prefix" {
  description = "Prefix for resource naming (e.g., mtu-sri-dev)"
  type        = string
}

variable "enable_cleanup_policy" {
  description = "Enable cleanup policy to limit stored images"
  type        = bool
  default     = true
}

variable "cleanup_keep_count" {
  description = "Number of most recent image versions to keep"
  type        = number
  default     = 10
}

variable "labels" {
  description = "Labels to apply to registry resources"
  type        = map(string)
  default     = {}
}
