# -----------------------------------------------------------------------------
# Main orchestration file for the dev environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

locals {
  naming_prefix = "${var.organization}-${var.project_name}-${var.environment}"
}

# ---------------------------------------------------------------------------
# Module: Labels
# ---------------------------------------------------------------------------

module "labels" {
  source = "../../modules/labels"

  environment  = var.environment
  project_name = var.project_name
  team         = var.team
  owner        = var.owner
  region       = var.region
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
  labels        = module.labels.standard

  depends_on = [module.project_apis]
}

# ---------------------------------------------------------------------------
# Module: IAM
# Service accounts + project-level roles (only those that cannot be
# granted at resource level: cloudsql.client, aiplatform.user,
# logging.logWriter). Resource-level roles are in each module below.
# ---------------------------------------------------------------------------

module "iam" {
  source = "../../modules/iam"

  project_id    = var.project_id
  naming_prefix = local.naming_prefix

  service_accounts = var.service_accounts

  deploy_impersonation = {
    deploy_as_app = {
      actor_sa_key  = "deploy"
      target_sa_key = "app"
    }
  }

  depends_on = [module.project_apis]
}

# ---------------------------------------------------------------------------
# Module: Secrets
# (already grants secretmanager.secretAccessor at resource level)
# ---------------------------------------------------------------------------

module "secrets" {
  source = "../../modules/secrets"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = module.labels.standard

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
  labels        = module.labels.user_labels

  vpc_self_link       = module.networking.vpc_self_link
  tier                = "db-f1-micro"
  deletion_protection = false

  depends_on = [module.networking, module.iam]
}

# ---------------------------------------------------------------------------
# Module: Storage
# Grants storage.objectViewer to the app SA at bucket level
# ---------------------------------------------------------------------------

module "storage" {
  source = "../../modules/storage"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = module.labels.standard
  force_destroy = true

  viewer_service_account_emails = {
    app = module.iam.service_account_emails["app"]
  }

  depends_on = [module.project_apis]
}

# ---------------------------------------------------------------------------
# Module: Registry
# Grants artifactregistry.writer to the deploy SA at repository level
# ---------------------------------------------------------------------------

module "registry" {
  source = "../../modules/registry"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = module.labels.standard

  writer_service_account_emails = {
    deploy = module.iam.service_account_emails["deploy"]
  }

  depends_on = [module.project_apis]
}

# ---------------------------------------------------------------------------
# Module: Compute (Cloud Run)
# Grants run.invoker to scheduler SA, run.admin to deploy SA
# ---------------------------------------------------------------------------

module "compute" {
  source = "../../modules/compute"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = module.labels.standard

  service_account_email = module.iam.service_account_emails["app"]
  vpc_connector_id      = module.networking.connector_id
  cpu                   = "1"
  memory                = "512Mi"
  timeout_seconds       = 300

  invoker_service_account_emails = {
    scheduler = module.iam.service_account_emails["scheduler"]
  }

  admin_service_account_emails = {
    deploy = module.iam.service_account_emails["deploy"]
  }

  depends_on = [
    module.networking,
    module.iam,
    module.secrets,
    module.database,
    module.storage,
    module.registry,
  ]
}

# ---------------------------------------------------------------------------
# Module: Scheduler
# ---------------------------------------------------------------------------

module "scheduler" {
  source = "../../modules/scheduler"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix

  target_uri                      = module.compute.service_uri
  scheduler_service_account_email = module.iam.service_account_emails["scheduler"]

  depends_on = [module.compute]
}

# ---------------------------------------------------------------------------
# Module: Logging
# ---------------------------------------------------------------------------

module "logging" {
  source = "../../modules/logging"

  project_id          = var.project_id
  naming_prefix       = local.naming_prefix
  archive_bucket_name = module.storage.bucket_names["logs-archive"]

  depends_on = [module.storage]
}

# ---------------------------------------------------------------------------
# Module: Monitoring
# ---------------------------------------------------------------------------

module "monitoring" {
  source = "../../modules/monitoring"

  project_id    = var.project_id
  naming_prefix = local.naming_prefix
  labels        = module.labels.user_labels

  alerts_enabled = false

  depends_on = [module.compute]
}
