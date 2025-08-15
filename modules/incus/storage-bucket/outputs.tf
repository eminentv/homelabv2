output "buckets" {
  description = "Information about created storage buckets"
  value       = local.bucket_info
}

output "bucket_names" {
  description = "List of created bucket names"
  value       = [for v in incus_storage_bucket.buckets : v.name]
}

output "buckets_by_pool" {
  description = "Buckets grouped by storage pool"
  value = {
    for pool in distinct([for v in local.bucket_info : v.pool]) : pool => {
      for k, v in local.bucket_info : k => v if v.pool == pool
    }
  }
}

output "s3_endpoints" {
  description = "S3 API endpoints for buckets"
  value = {
    for k, v in local.bucket_info : k => v.s3_url
    if v.s3_enabled
  }
}

output "s3_credentials" {
  description = "S3 credential information (without secrets)"
  value = {
    for k, v in incus_storage_bucket_key.s3_keys : k => {
      bucket_name = v.bucket_name
      key_name    = v.name
      access_key  = v.access_key
      # secret_key intentionally omitted for security
    }
  }
  sensitive = true
}

output "bucket_paths" {
  description = "Map of bucket names to their full resource identifiers"
  value = {
    for k, v in incus_storage_bucket.buckets : k => "${v.remote}:${v.project}:${v.pool}/${v.name}"
  }
}