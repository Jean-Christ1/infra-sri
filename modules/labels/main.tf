# -----------------------------------------------------------------------------
# Labels module
# Centralizes the labeling convention for all GCP resources
# Author: Armand Amoussou
# -----------------------------------------------------------------------------
#
# GCP label constraints (official documentation):
#   - Max 64 labels per resource
#   - Keys: 1-63 chars, lowercase letters/digits/underscores/dashes
#   - Values: 0-63 chars, lowercase letters/digits/underscores/dashes
#   - Keys must start with a lowercase letter
#
# Label application strategy:
#   - Resources with top-level `labels`: use provider default_labels + module output
#   - Resources with `user_labels` (Cloud SQL, Monitoring): use module output directly
#   - Resources without label support: no labels possible (VPC, subnet, firewall,
#     scheduler, logging sink, service account, project service)
# -----------------------------------------------------------------------------

locals {
  # Convert full region name to Manitou short code
  # Example: europe-west1 -> ew1, europe-north1 -> en1, europe-central2 -> ec2
  region_parts = regex("^europe-(\\w+)(\\d+)$", var.region)
  region_short = "${substr(local.region_parts[0], 0, 1)}${local.region_parts[1]}"

  # Map environment to Manitou lifecycle label
  lifecycle_map = {
    dev = "dev"
    rec = "rec"
    prd = "prd"
  }

  # Standard labels applied to all resources that support labeling
  standard_labels = {
    environment = var.environment
    project     = var.project_name
    team        = var.team
    managed_by  = "terraform"
    domain      = var.domain
    owner       = var.owner
    region      = local.region_short
    lifecycle   = local.lifecycle_map[var.environment]
  }

  # Merged labels: standard + any extra labels passed by the caller
  all_labels = merge(local.standard_labels, var.extra_labels)
}
