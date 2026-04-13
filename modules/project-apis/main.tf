# -----------------------------------------------------------------------------
# API activation module
# Enables required GCP APIs on the project
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

resource "google_project_service" "apis" {
  for_each = toset(var.api_list)

  project            = var.project_id
  service            = each.value
  disable_on_destroy = var.disable_on_destroy

  timeouts {
    create = "10m"
    update = "10m"
  }
}
