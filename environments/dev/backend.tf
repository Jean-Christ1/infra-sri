# -----------------------------------------------------------------------------
# Remote state backend configuration for the dev environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

terraform {
  backend "gcs" {
    bucket = "mtu-sri-dev-tfstate"
    prefix = "terraform/state"
  }
}
