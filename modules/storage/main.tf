# -----------------------------------------------------------------------------
# Storage module
# Provisions GCS buckets with lifecycle policies
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

resource "google_storage_bucket" "buckets" {
  for_each = var.buckets

  name          = "${var.naming_prefix}-gcs-${each.key}"
  project       = var.project_id
  location      = var.region
  storage_class = each.value.storage_class
  force_destroy = var.force_destroy

  uniform_bucket_level_access = true

  versioning {
    enabled = each.value.versioning
  }

  dynamic "lifecycle_rule" {
    for_each = each.value.retention_days != null ? [each.value.retention_days] : []

    content {
      action {
        type = "Delete"
      }
      condition {
        age = lifecycle_rule.value
      }
    }
  }

  labels = var.labels
}

# ---------------------------------------------------------------------------
# Resource-level IAM: grant objectViewer on specific buckets
# ---------------------------------------------------------------------------

locals {
  bucket_viewer_pairs = flatten([
    for bucket_key, bucket in google_storage_bucket.buckets : [
      for sa_key, sa_email in var.viewer_service_account_emails : {
        bucket_key = bucket_key
        sa_key     = sa_key
        bucket     = bucket.name
        email      = sa_email
      }
    ]
  ])
}

resource "google_storage_bucket_iam_member" "viewers" {
  for_each = {
    for pair in local.bucket_viewer_pairs : "${pair.bucket_key}-${pair.sa_key}" => pair
  }

  bucket = each.value.bucket
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${each.value.email}"
}
