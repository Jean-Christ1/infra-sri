# -----------------------------------------------------------------------------
# Remote state backend configuration for the dev environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

terraform {
  backend "gcs" {
    bucket = "man-sri-np-tfstate"
    prefix = "terraform/state/dev"
  }
}
