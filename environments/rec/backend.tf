# -----------------------------------------------------------------------------
# Remote state backend configuration for the rec environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

terraform {
  backend "gcs" {
    bucket = "man-sri-rec-tfstate"
    prefix = "terraform/state"
  }
}
