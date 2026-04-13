# -----------------------------------------------------------------------------
# Input variables for the IAM module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "naming_prefix" {
  description = "Prefix for resource naming (e.g., man-sri-dev)"
  type        = string
}

variable "service_accounts" {
  description = "Map of service accounts to create with their project-level roles"
  type = map(object({
    display_name  = string
    description   = string
    project_roles = list(string)
  }))

  validation {
    condition = alltrue([
      for sa in values(var.service_accounts) : !contains(sa.project_roles, "roles/owner") && !contains(sa.project_roles, "roles/editor")
    ])
    error_message = "Service accounts must not have Owner or Editor roles."
  }
}

variable "deploy_impersonation" {
  description = "Map of SA impersonation bindings (deploy SA acts as app SA)"
  type = map(object({
    actor_sa_key  = string
    target_sa_key = string
  }))
  default = {}
}
