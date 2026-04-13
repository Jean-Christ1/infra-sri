# -----------------------------------------------------------------------------
# Outputs for the storage module
# Author: Armand Amoussou
# -----------------------------------------------------------------------------

output "bucket_names" {
  description = "Map of bucket keys to their names"
  value = {
    for key, bucket in google_storage_bucket.buckets : key => bucket.name
  }
}

output "bucket_urls" {
  description = "Map of bucket keys to their URLs"
  value = {
    for key, bucket in google_storage_bucket.buckets : key => bucket.url
  }
}
