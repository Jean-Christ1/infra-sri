# -----------------------------------------------------------------------------
# Main orchestration file for the dev environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

locals {
  common_labels = merge(
    {
      environment = var.environment
      project     = var.project_name
      team        = var.team
      managed_by  = "terraform"
    },
    var.labels
  )

  naming_prefix = "${var.organization}-${var.project_name}-${var.environment}"
}

# Module calls will be added sequentially as modules are implemented
