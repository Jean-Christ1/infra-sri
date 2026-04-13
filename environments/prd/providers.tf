# -----------------------------------------------------------------------------
# Provider configuration for the prd environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

provider "google" {
  project = var.project_id
  region  = var.region
}

provider "google-beta" {
  project = var.project_id
  region  = var.region
}
