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
  extra_labels = var.labels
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
# Module: IAM (references admin-provisioned SAs only)
# ---------------------------------------------------------------------------

module "iam" {
  source = "../../modules/iam"

  project_id = var.project_id
  service_account_emails = {
    runtime = var.runtime_sa_email
    cicd    = var.cicd_sa_email
  }

  depends_on = [module.project_apis]
}

# ---------------------------------------------------------------------------
# Module: Networking (consumes Shared VPC from admin's host project)
# ---------------------------------------------------------------------------

module "networking" {
  source = "../../modules/networking"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = module.labels.standard

  shared_vpc_host_project_id = var.shared_vpc_host_project_id
  shared_vpc_name            = var.shared_vpc_name
  shared_subnet_name         = var.shared_subnet_name
  connector_cidr             = var.connector_cidr

  depends_on = [module.project_apis]
}

# ---------------------------------------------------------------------------
# Module: Database (Cloud SQL + random password)
# ---------------------------------------------------------------------------

module "database" {
  source = "../../modules/database"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = module.labels.user_labels

  vpc_self_link       = module.networking.vpc_self_link
  db_user             = var.db_user
  tier                = "db-f1-micro"
  deletion_protection = false

  depends_on = [module.networking]
}

# ---------------------------------------------------------------------------
# Module: Secrets (secret shells + initial versions from database)
# ---------------------------------------------------------------------------

module "secrets" {
  source = "../../modules/secrets"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = module.labels.standard

  app_service_account_email = module.iam.service_account_emails["runtime"]

  secret_values = {
    "db-host"     = module.database.private_ip_address
    "db-user"     = module.database.db_user
    "db-password" = module.database.db_password
    "db-name"     = module.database.database_name
  }

  depends_on = [module.iam, module.database]
}

# ---------------------------------------------------------------------------
# Module: Storage
# ---------------------------------------------------------------------------

module "storage" {
  source = "../../modules/storage"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = module.labels.standard
  force_destroy = true

  viewer_service_account_emails = {
    runtime = module.iam.service_account_emails["runtime"]
  }

  depends_on = [module.project_apis]
}

# ---------------------------------------------------------------------------
# Module: Registry
# ---------------------------------------------------------------------------

module "registry" {
  source = "../../modules/registry"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = module.labels.standard

  writer_service_account_emails = {
    cicd = module.iam.service_account_emails["cicd"]
  }

  depends_on = [module.project_apis]
}

# ---------------------------------------------------------------------------
# Module: Compute (Cloud Run) — runtime SA + secret env vars wired in
# ---------------------------------------------------------------------------

module "compute" {
  source = "../../modules/compute"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = module.labels.standard

  service_account_email = module.iam.service_account_emails["runtime"]
  vpc_connector_id      = module.networking.connector_id
  cpu                   = "1"
  memory                = "512Mi"
  timeout_seconds       = 300

  environment_variables = {
    GCP_PROJECT_ID     = var.project_id
    VERTEX_AI_PROJECT  = var.project_id
    VERTEX_AI_LOCATION = var.region
    VERTEX_AI_MODEL    = "gemini-2.0-flash"
    DB_PORT            = "5432"
    DB_NAME            = var.db_name
    LLM_PROVIDER       = "vertex_ai"
    ENVIRONMENT        = var.environment
    LOG_LEVEL          = "DEBUG"
  }

  secret_environment_variables = {
    DB_HOST = {
      secret_id = module.secrets.secret_ids["db-host"]
      version   = "latest"
    }
    DB_USER = {
      secret_id = module.secrets.secret_ids["db-user"]
      version   = "latest"
    }
    DB_PASSWORD = {
      secret_id = module.secrets.secret_ids["db-password"]
      version   = "latest"
    }
    APP_SECRET_KEY = {
      secret_id = module.secrets.secret_ids["app-secret-key"]
      version   = "latest"
    }
    NEWS_API_KEY = {
      secret_id = module.secrets.secret_ids["news-api-key"]
      version   = "latest"
    }
  }

  invoker_service_account_emails = {
    scheduler = module.iam.service_account_emails["runtime"]
  }

  admin_service_account_emails = {
    cicd = module.iam.service_account_emails["cicd"]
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
  scheduler_service_account_email = module.iam.service_account_emails["runtime"]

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
