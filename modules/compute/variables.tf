# -----------------------------------------------------------------------------
# Input variables for the compute module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "region" {
  description = "GCP region for Cloud Run deployment"
  type        = string
}

variable "naming_prefix" {
  description = "Prefix for resource naming (e.g., mtu-sri-dev)"
  type        = string
}

variable "container_image" {
  description = "Docker image URL from Artifact Registry"
  type        = string
  default     = "us-docker.pkg.dev/cloudrun/container/hello"
}

variable "service_account_email" {
  description = "Email of the service account for Cloud Run"
  type        = string
}

variable "vpc_connector_id" {
  description = "ID of the Serverless VPC Access connector"
  type        = string
}

variable "cpu" {
  description = "CPU allocation for the Cloud Run container"
  type        = string
  default     = "1"
}

variable "memory" {
  description = "Memory allocation for the Cloud Run container"
  type        = string
  default     = "512Mi"
}

variable "min_instances" {
  description = "Minimum number of Cloud Run instances (0 for scale-to-zero)"
  type        = number
  default     = 0
}

variable "max_instances" {
  description = "Maximum number of Cloud Run instances"
  type        = number
  default     = 3
}

variable "timeout_seconds" {
  description = "Request timeout in seconds"
  type        = number
  default     = 300
}

variable "ingress" {
  description = "Ingress settings for Cloud Run"
  type        = string
  default     = "INGRESS_TRAFFIC_INTERNAL_ONLY"

  validation {
    condition = contains([
      "INGRESS_TRAFFIC_ALL",
      "INGRESS_TRAFFIC_INTERNAL_ONLY",
      "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER",
    ], var.ingress)
    error_message = "Must be a valid Cloud Run ingress setting."
  }
}

variable "environment_variables" {
  description = "Non-sensitive environment variables for the container"
  type        = map(string)
  default     = {}
}

variable "secret_environment_variables" {
  description = "Secret-backed environment variables (references to Secret Manager)"
  type = map(object({
    secret_id = string
    version   = string
  }))
  default = {}
}

variable "labels" {
  description = "Labels to apply to Cloud Run resources"
  type        = map(string)
  default     = {}
}

variable "invoker_service_account_emails" {
  description = "Map of service account emails to grant run.invoker on this service"
  type        = map(string)
  default     = {}
}

variable "admin_service_account_emails" {
  description = "Map of service account emails to grant run.admin on this service"
  type        = map(string)
  default     = {}
}
