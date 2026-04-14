# -----------------------------------------------------------------------------
# Main orchestration file for the prd environment
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

locals {
  naming_prefix = "${var.organization}-${var.project_name}-${var.environment}"
}

module "labels" {
  source = "../../modules/labels"

  environment  = var.environment
  project_name = var.project_name
  team         = var.team
  owner        = var.owner
  region       = var.region
  extra_labels = var.labels
}

module "project_apis" {
  source = "../../modules/project-apis"

  project_id = var.project_id
  api_list   = var.api_list
}

module "iam" {
  source = "../../modules/iam"

  project_id = var.project_id
  service_account_emails = {
    runtime = var.runtime_sa_email
    cicd    = var.cicd_sa_email
  }

  depends_on = [module.project_apis]
}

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

module "database" {
  source = "../../modules/database"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = module.labels.user_labels

  vpc_self_link          = module.networking.vpc_self_link
  db_user                = var.db_user
  tier                   = "db-custom-2-7680"
  availability_type      = "REGIONAL"
  deletion_protection    = true
  point_in_time_recovery = true

  depends_on = [module.networking]
}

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

module "storage" {
  source = "../../modules/storage"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = module.labels.standard

  viewer_service_account_emails = {
    runtime = module.iam.service_account_emails["runtime"]
  }

  depends_on = [module.project_apis]
}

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

module "compute" {
  source = "../../modules/compute"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix
  labels        = module.labels.standard

  service_account_email = module.iam.service_account_emails["runtime"]
  vpc_connector_id      = module.networking.connector_id
  cpu                   = "2"
  memory                = "2Gi"
  timeout_seconds       = 900

  environment_variables = {
    GCP_PROJECT_ID     = var.project_id
    VERTEX_AI_PROJECT  = var.project_id
    VERTEX_AI_LOCATION = var.region
    VERTEX_AI_MODEL    = "gemini-2.0-flash"
    DB_PORT            = "5432"
    DB_NAME            = var.db_name
    LLM_PROVIDER       = "vertex_ai"
    ENVIRONMENT        = var.environment
    LOG_LEVEL          = "INFO"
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

module "scheduler" {
  source = "../../modules/scheduler"

  project_id    = var.project_id
  region        = var.region
  naming_prefix = local.naming_prefix

  target_uri                      = module.compute.service_uri
  scheduler_service_account_email = module.iam.service_account_emails["runtime"]

  depends_on = [module.compute]
}

module "logging" {
  source = "../../modules/logging"

  project_id          = var.project_id
  naming_prefix       = local.naming_prefix
  archive_bucket_name = module.storage.bucket_names["logs-archive"]

  depends_on = [module.storage]
}

module "monitoring" {
  source = "../../modules/monitoring"

  project_id    = var.project_id
  naming_prefix = local.naming_prefix
  labels        = module.labels.user_labels

  alerts_enabled = true

  depends_on = [module.compute]
}
