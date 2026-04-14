# -----------------------------------------------------------------------------
# Remote state backend configuration for the prd environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

terraform {
  backend "gcs" {
    bucket = "man-sri-p-tfstate"
    prefix = "terraform/state/prd"
  }
}
