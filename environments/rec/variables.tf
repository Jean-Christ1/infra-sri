# -----------------------------------------------------------------------------
# Input variables for the rec environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID for the rec environment"
  type        = string
  default     = "man-prj-sri-np"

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

# ---------------------------------------------------------------------------
# Service Accounts provisioned by the Manitou platform admin
# ---------------------------------------------------------------------------

variable "runtime_sa_email" {
  description = "Email of the Cloud Run runtime SA (provisioned by admin)"
  type        = string
  default     = "sa-man-np-run-ops@man-prj-sri-np.iam.gserviceaccount.com"
}

variable "cicd_sa_email" {
  description = "Email of the Azure DevOps CI/CD SA (provisioned by admin)"
  type        = string
  default     = "sa-man-np-ado-devops@man-prj-sri-np.iam.gserviceaccount.com"
}

# ---------------------------------------------------------------------------
# Shared VPC (host project) — managed by the Manitou platform admin
# ---------------------------------------------------------------------------

variable "shared_vpc_host_project_id" {
  description = "GCP project ID of the Shared VPC host (non-prod host project)"
  type        = string
  default     = "man-host-project-non--3e952e05"
}

variable "shared_vpc_name" {
  description = "Name of the shared VPC in the host project"
  type        = string
}

variable "shared_subnet_name" {
  description = "Name of the shared subnet consumed by this service project"
  type        = string
}

variable "connector_cidr" {
  description = "CIDR range for the Serverless VPC Access connector (must be /28, coordinated with admin)"
  type        = string

  validation {
    condition     = can(cidrhost(var.connector_cidr, 0))
    error_message = "Must be a valid CIDR notation."
  }
}

# ---------------------------------------------------------------------------
# Database
# ---------------------------------------------------------------------------

variable "db_user" {
  description = "Name of the PostgreSQL application user"
  type        = string
  default     = "sri_app"
}

variable "db_name" {
  description = "Name of the PostgreSQL application database"
  type        = string
  default     = "sri"
}

# ---------------------------------------------------------------------------
# API Activation
# ---------------------------------------------------------------------------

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
    "bigquery.googleapis.com",
  ]
}
