# -----------------------------------------------------------------------------
# Input variables for the API activation module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID where APIs will be enabled"
  type        = string
}

variable "api_list" {
  description = "List of GCP API identifiers to activate"
  type        = list(string)

  validation {
    condition     = length(var.api_list) > 0
    error_message = "At least one API must be specified."
  }
}

variable "disable_on_destroy" {
  description = "Whether to disable APIs when the resource is destroyed"
  type        = bool
  default     = false
}
