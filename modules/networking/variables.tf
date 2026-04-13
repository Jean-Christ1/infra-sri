# -----------------------------------------------------------------------------
# Input variables for the networking module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region for networking resources"
  type        = string
}

variable "naming_prefix" {
  description = "Prefix for resource naming (e.g., mtu-sri-dev)"
  type        = string
}

variable "create_vpc" {
  description = "Whether to create a new VPC or use an existing one"
  type        = bool
  default     = true
}

variable "existing_vpc_self_link" {
  description = "Self link of existing VPC (required if create_vpc is false)"
  type        = string
  default     = ""
}

variable "existing_vpc_name" {
  description = "Name of existing VPC (required if create_vpc is false)"
  type        = string
  default     = ""
}

variable "subnet_cidr" {
  description = "CIDR range for the SRI subnet"
  type        = string
  default     = "10.0.1.0/24"

  validation {
    condition     = can(cidrhost(var.subnet_cidr, 0))
    error_message = "Must be a valid CIDR notation."
  }
}

variable "connector_cidr" {
  description = "CIDR range for the Serverless VPC Access connector (must be /28)"
  type        = string
  default     = "10.8.0.0/28"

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
  description = "Labels to apply to networking resources"
  type        = map(string)
  default     = {}
}
