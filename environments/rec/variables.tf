# -----------------------------------------------------------------------------
# Input variables for the rec environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID for the rec environment"
  type        = string

  validation {
    condition     = length(var.project_id) > 0
    error_message = "Project ID must not be empty."
  }
}

variable "region" {
  description = "GCP region for resource deployment"
  type        = string
  default     = "europe-west1"

  validation {
    condition     = can(regex("^europe-", var.region))
    error_message = "Region must be in Europe for GDPR compliance."
  }
}

variable "environment" {
  description = "Environment identifier (dev, rec, prd)"
  type        = string
  default     = "rec"
}

variable "organization" {
  description = "Short organization identifier for naming convention"
  type        = string
  default     = "mtu"
}

variable "project_name" {
  description = "Short project identifier for naming convention"
  type        = string
  default     = "sri"
}

variable "team" {
  description = "Team responsible for the resources"
  type        = string
  default     = "data-platform"
}

variable "labels" {
  description = "Common labels applied to all resources"
  type        = map(string)
  default     = {}
}

variable "api_list" {
  description = "List of GCP APIs to enable on the project"
  type        = list(string)
  default = [
    "run.googleapis.com",
    "artifactregistry.googleapis.com",
    "sqladmin.googleapis.com",
    "secretmanager.googleapis.com",
    "logging.googleapis.com",
    "aiplatform.googleapis.com",
    "iam.googleapis.com",
    "compute.googleapis.com",
    "vpcaccess.googleapis.com",
    "cloudscheduler.googleapis.com",
    "storage.googleapis.com",
    "monitoring.googleapis.com",
  ]
}
