# -----------------------------------------------------------------------------
# Main orchestration file for the rec environment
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

# ---------------------------------------------------------------------------
# Module: API Activation
# ---------------------------------------------------------------------------

module "project_apis" {
  source = "../../modules/project-apis"

  project_id = var.project_id
  api_list   = var.api_list
}

# ---------------------------------------------------------------------------
# Module: Networking
# ---------------------------------------------------------------------------

module "networking" {
  source = "../../modules/networking"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = local.common_labels

  depends_on = [module.project_apis]
}

# ---------------------------------------------------------------------------
# Module: IAM
# ---------------------------------------------------------------------------

module "iam" {
  source = "../../modules/iam"

  project_id    = var.project_id
  naming_prefix = local.naming_prefix

  service_accounts = var.service_accounts

  depends_on = [module.project_apis]
}

# ---------------------------------------------------------------------------
# Module: Secrets
# ---------------------------------------------------------------------------

module "secrets" {
  source = "../../modules/secrets"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = local.common_labels

  app_service_account_email = module.iam.service_account_emails["app"]

  depends_on = [module.iam]
}

# ---------------------------------------------------------------------------
# Module: Database
# ---------------------------------------------------------------------------

module "database" {
  source = "../../modules/database"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = local.common_labels

  vpc_self_link       = module.networking.vpc_self_link
  tier                = "db-custom-2-7680"
  deletion_protection = true

  depends_on = [module.networking, module.iam]
}
