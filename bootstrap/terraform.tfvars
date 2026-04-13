# -----------------------------------------------------------------------------
# Variable values for bootstrap
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

region = "europe-west1"

state_buckets = {
  dev = {
    name       = "mtu-sri-dev-tfstate"
    project_id = "man-prj-sri-np"
  }
  rec = {
    name       = "man-sri-rec-tfstate"
    project_id = "man-prj-sri-np"
  }
  prd = {
    name       = "man-sri-prd-tfstate"
    project_id = "man-prj-sri-p"
  }
}

project_ids = [
  "man-prj-sri-np",
  "man-prj-sri-p",
]
