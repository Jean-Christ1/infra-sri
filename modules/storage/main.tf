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
