# -----------------------------------------------------------------------------
# Input variables for the networking module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID of the service project (where the connector is created)"
  type        = string
}

variable "region" {
  description = "GCP region for networking resources"
  type        = string
}

variable "naming_prefix" {
  description = "Prefix for resource naming (e.g., man-sri-dev)"
  type        = string
}

variable "shared_vpc_host_project_id" {
  description = "GCP project ID of the Shared VPC host (managed by admin)"
  type        = string
}

variable "shared_vpc_name" {
  description = "Name of the Shared VPC network in the host project"
  type        = string
}

variable "shared_subnet_name" {
  description = "Name of the Shared VPC subnet consumed by this service project"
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

variable "connector_min_instances" {
  description = "Minimum number of VPC connector instances"
  type        = number
  default     = 2
}

variable "connector_max_instances" {
  description = "Maximum number of VPC connector instances"
  type        = number
  default     = 3
}

variable "labels" {
  description = "Labels to apply to networking resources (informational)"
  type        = map(string)
  default     = {}
}
