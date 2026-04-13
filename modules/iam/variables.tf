# -----------------------------------------------------------------------------
# Input variables for the IAM module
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

variable "service_accounts" {
  description = "Map of service accounts to create with their roles"
  type = map(object({
    display_name = string
    description  = string
    roles        = list(string)
  }))

  validation {
    condition = alltrue([
      for sa in values(var.service_accounts) : !contains(sa.roles, "roles/owner") && !contains(sa.roles, "roles/editor")
    ])
    error_message = "Service accounts must not have Owner or Editor roles."
  }
}
