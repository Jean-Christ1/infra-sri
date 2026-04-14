# -----------------------------------------------------------------------------
# Variable values for bootstrap
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

region = "europe-west1"

state_buckets = {
  np = {
    name       = "man-sri-np-tfstate"
    project_id = "man-prj-sri-np"
  }
  p = {
    name       = "man-sri-p-tfstate"
    project_id = "man-prj-sri-p"
  }
}

project_ids = [
  "man-prj-sri-np",
  "man-prj-sri-p",
]
