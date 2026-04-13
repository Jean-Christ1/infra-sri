# -----------------------------------------------------------------------------
# Input variables for the secrets module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region for secret replication"
  type        = string
}

variable "naming_prefix" {
  description = "Prefix for resource naming (e.g., mtu-sri-dev)"
  type        = string
}

variable "secrets" {
  description = "Map of secret identifiers to their descriptions"
  type        = map(string)
  default = {
    "db-host"        = "Cloud SQL instance host address"
    "db-user"        = "Database username"
    "db-password"    = "Database password"
    "db-name"        = "Database name"
    "app-secret-key" = "FastAPI application secret key"
    "news-api-key"   = "External news source API key"
  }
}

variable "app_service_account_email" {
  description = "Email of the application service account that needs secret access"
  type        = string
}

variable "labels" {
  description = "Labels to apply to secret resources"
  type        = map(string)
  default     = {}
}
