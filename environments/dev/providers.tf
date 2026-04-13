# -----------------------------------------------------------------------------
# Provider configuration for the dev environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

provider "google" {
  project        = var.project_id
  region         = var.region
  default_labels = module.labels.default_labels
}

provider "google-beta" {
  project        = var.project_id
  region         = var.region
  default_labels = module.labels.default_labels
}
