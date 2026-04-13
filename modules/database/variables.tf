# -----------------------------------------------------------------------------
# Input variables for the database module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region for Cloud SQL instance"
  type        = string
}

variable "naming_prefix" {
  description = "Prefix for resource naming (e.g., mtu-sri-dev)"
  type        = string
}

variable "database_version" {
  description = "PostgreSQL version for the Cloud SQL instance"
  type        = string
  default     = "POSTGRES_15"
}

variable "tier" {
  description = "Machine type tier for the Cloud SQL instance"
  type        = string
  default     = "db-custom-2-7680"
}

variable "availability_type" {
  description = "Availability type: REGIONAL for HA, ZONAL for single zone"
  type        = string
  default     = "ZONAL"

  validation {
    condition     = contains(["ZONAL", "REGIONAL"], var.availability_type)
    error_message = "Must be ZONAL or REGIONAL."
  }
}

variable "disk_size_gb" {
  description = "Initial disk size in GB (auto-resize enabled)"
  type        = number
  default     = 20
}

variable "vpc_self_link" {
  description = "Self link of the VPC for private IP connectivity"
  type        = string
}

variable "deletion_protection" {
  description = "Enable deletion protection for the instance"
  type        = bool
  default     = true
}

variable "backup_retention_days" {
  description = "Number of days to retain backups"
  type        = number
  default     = 7
}

variable "point_in_time_recovery" {
  description = "Enable point-in-time recovery"
  type        = bool
  default     = true
}

variable "max_connections" {
  description = "Maximum number of database connections"
  type        = number
  default     = 100
}

variable "db_user" {
  description = "Database application user name"
  type        = string
  default     = "sri_app"
}

variable "db_password" {
  description = "Database application user password (should come from Secret Manager)"
  type        = string
  sensitive   = true
  default     = "CHANGE_ME_VIA_SECRET_MANAGER"
}

variable "labels" {
  description = "Labels to apply to database resources"
  type        = map(string)
  default     = {}
}
