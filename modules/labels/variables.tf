# -----------------------------------------------------------------------------
# Input variables for the labels module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "environment" {
  description = "Environment identifier (dev, rec, prd)"
  type        = string

  validation {
    condition     = contains(["dev", "rec", "prd"], var.environment)
    error_message = "Environment must be one of: dev, rec, prd."
  }
}

variable "project_name" {
  description = "Short project identifier for labeling (e.g., sri)"
  type        = string
}

variable "team" {
  description = "Team responsible for the resources (e.g., supply-chain)"
  type        = string
}

variable "owner" {
  description = "Resource owner identifier from the organization directory"
  type        = string
}

variable "region" {
  description = "GCP region used for deployment (e.g., europe-west1)"
  type        = string

  validation {
    condition     = can(regex("^europe-", var.region))
    error_message = "Region must be in Europe for GDPR compliance."
  }
}

variable "domain" {
  description = "Business domain for the resources (Manitou organizational label)"
  type        = string
  default     = "supply-chain"
}

variable "extra_labels" {
  description = "Additional labels to merge with the standard set"
  type        = map(string)
  default     = {}
}
