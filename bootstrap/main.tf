# -----------------------------------------------------------------------------
# Bootstrap configuration
# Creates the GCS buckets used as Terraform remote state backends.
# This configuration uses a LOCAL backend (no remote state needed for itself).
#
# Usage:
#   cd bootstrap
#   terraform init
#   terraform plan -var-file=terraform.tfvars
#   terraform apply -var-file=terraform.tfvars
#
# This is a one-time operation per project. After the buckets exist,
# the main infrastructure code in environments/ can use them as backends.
#
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

resource "google_storage_bucket" "tfstate" {
  for_each = var.state_buckets

  name     = each.value.name
  project  = each.value.project_id
  location = var.region

  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  lifecycle_rule {
    condition {
      num_newer_versions = 10
    }
    action {
      type = "Delete"
    }
  }

  labels = {
    environment = each.key
    project     = "sri"
    managed_by  = "terraform"
    purpose     = "tfstate"
    domain      = "supply-chain"
  }
}

resource "google_project_service" "iam_api" {
  for_each = toset(var.project_ids)

  project            = each.value
  service            = "iam.googleapis.com"
  disable_on_destroy = false

  timeouts {
    create = "10m"
    update = "10m"
  }
}
