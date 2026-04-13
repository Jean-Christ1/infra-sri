# -----------------------------------------------------------------------------
# Input variables for the prd environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID for the prd environment"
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
  default     = "prd"
}

variable "organization" {
  description = "Short organization identifier for naming convention"
  type        = string
  default     = "man"
}

variable "project_name" {
  description = "Short project identifier for naming convention"
  type        = string
  default     = "sri"
}

variable "team" {
  description = "Team responsible for the resources"
  type        = string
  default     = "supply-chain"
}

variable "owner" {
  description = "Resource owner identifier from the organization directory (Manitou label)"
  type        = string
}

variable "labels" {
  description = "Additional labels to merge with the standard set"
  type        = map(string)
  default     = {}
}

variable "service_accounts" {
  description = "Map of service accounts to create with their roles"
  type = map(object({
    display_name = string
    description  = string
    roles        = list(string)
  }))
  default = {
    app = {
      display_name = "SRI Application Service Account"
      description  = "Used by Cloud Run to access Cloud SQL, Secret Manager, Vertex AI"
      roles = [
        "roles/cloudsql.client",
        "roles/secretmanager.secretAccessor",
        "roles/aiplatform.user",
        "roles/logging.logWriter",
        "roles/storage.objectViewer",
      ]
    }
    deploy = {
      display_name = "SRI CI/CD Deployment Service Account"
      description  = "Used by CI/CD pipeline to build and deploy containers"
      roles = [
        "roles/artifactregistry.writer",
        "roles/run.admin",
        "roles/iam.serviceAccountUser",
      ]
    }
    scheduler = {
      display_name = "SRI Cloud Scheduler Service Account"
      description  = "Used by Cloud Scheduler to invoke Cloud Run"
      roles = [
        "roles/run.invoker",
      ]
    }
  }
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
