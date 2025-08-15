terraform {
  required_providers {
    incus = {
      source  = "lxc/incus"
      version = "~> 0.1"
    }
  }
}

# Storage buckets
resource "incus_storage_bucket" "buckets" {
  for_each = var.buckets

  name        = each.key
  pool        = each.value.pool
  description = each.value.description
  project     = each.value.project != null ? each.value.project : var.default_project
  remote      = each.value.remote != null ? each.value.remote : var.default_remote

  # Merge configurations
  config = merge(
    var.default_config,
    each.value.config,
    var.tags,
    # Add quota if specified
    each.value.quota != null ? { "quota" = each.value.quota } : {},
    # Enable S3 API if credentials provided or globally enabled
    (each.value.s3_credentials != null || var.enable_s3_api) ? { "s3.enable" = "true" } : {}
  )

  # Set location for distributed storage
  location = each.value.location

  # Content sourcing
  content_type = each.value.content_type
  source       = each.value.source
  backup_file  = each.value.backup_file

  lifecycle {
    # Prevent accidental deletion of buckets with data
    prevent_destroy = true
    
    # Ignore quota changes after creation (manual adjustments)
    ignore_changes = [
      config["quota"]
    ]
  }
}

# S3 credentials management (if provided)
resource "incus_storage_bucket_key" "s3_keys" {
  for_each = {
    for k, v in var.buckets : k => v 
    if v.s3_credentials != null
  }

  bucket_name = incus_storage_bucket.buckets[each.key].name
  pool        = incus_storage_bucket.buckets[each.key].pool
  name        = "${each.key}-s3-key"
  description = "S3 API key for bucket ${each.key}"
  
  access_key = each.value.s3_credentials.access_key
  secret_key = each.value.s3_credentials.secret_key
  
  project = each.value.project != null ? each.value.project : var.default_project
  remote  = each.value.remote != null ? each.value.remote : var.default_remote

  depends_on = [incus_storage_bucket.buckets]
}

# Output bucket information
locals {
  bucket_info = {
    for k, v in incus_storage_bucket.buckets : k => {
      name          = v.name
      pool          = v.pool
      description   = v.description
      location      = v.location
      s3_url        = v.s3_url
      used_by       = v.used_by
      project       = v.project
      remote        = v.remote
      creation_date = v.creation_date
      quota         = try(v.config["quota"], "")
      s3_enabled    = try(v.config["s3.enable"], "false") == "true"
    }
  }
}