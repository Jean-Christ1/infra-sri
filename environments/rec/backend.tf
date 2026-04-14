# -----------------------------------------------------------------------------
# Remote state backend configuration for the rec environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

terraform {
  backend "gcs" {
    bucket = "man-sri-np-tfstate"
    prefix = "terraform/state/rec"
  }
}
