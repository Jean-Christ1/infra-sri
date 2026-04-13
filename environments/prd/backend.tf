# -----------------------------------------------------------------------------
# Remote state backend configuration for the prd environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

terraform {
  backend "gcs" {
    bucket = "mtu-sri-prd-tfstate"
    prefix = "terraform/state"
  }
}
