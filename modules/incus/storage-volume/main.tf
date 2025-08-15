terraform {
  required_providers {
    incus = {
      source  = "lxc/incus"
      version = "~> 0.1"
    }
  }
}

# Primary storage volumes
resource "incus_storage_volume" "volumes" {
  for_each = var.volumes

  name        = each.key
  pool        = each.value.pool
  type        = each.value.type
  description = each.value.description
  project     = each.value.project != null ? each.value.project : var.default_project
  remote      = each.value.remote != null ? each.value.remote : var.default_remote

  # Merge default config with volume-specific config
  config = merge(
    var.default_config,
    each.value.config,
    var.tags
  )

  # Set target for clustered storage
  target = each.value.target

  # Handle volume size
  dynamic "config" {
    for_each = each.value.size != null ? [1] : []
    content {
      size = each.value.size
    }
  }

  # Content sourcing for volume creation
  content_type = each.value.content_type
  source       = each.value.source
  backup_file  = each.value.backup_file

  lifecycle {
    # Prevent accidental deletion of volumes with data
    prevent_destroy = true
    
    # Ignore size changes after creation (manual resizing)
    ignore_changes = [
      config["size"]
    ]
  }
}

# Volume snapshots
resource "incus_storage_volume_snapshot" "snapshots" {
  for_each = {
    for combo in flatten([
      for vol_key, vol in var.volumes : [
        for snap_key, snap in vol.snapshots : {
          volume_key  = vol_key
          snapshot_key = snap_key
          snapshot     = snap
          volume       = vol
        }
      ]
    ]) : "${combo.volume_key}-${combo.snapshot_key}" => combo
  }

  volume_name = incus_storage_volume.volumes[each.value.volume_key].name
  pool        = incus_storage_volume.volumes[each.value.volume_key].pool
  name        = each.value.snapshot.name
  stateful    = each.value.snapshot.stateful
  expires_at  = each.value.snapshot.expires_at
  project     = each.value.volume.project != null ? each.value.volume.project : var.default_project
  remote      = each.value.volume.remote != null ? each.value.volume.remote : var.default_remote

  depends_on = [incus_storage_volume.volumes]
}

# Output volume information for other modules
locals {
  volume_info = {
    for k, v in incus_storage_volume.volumes : k => {
      name           = v.name
      pool           = v.pool
      type           = v.type
      size           = try(v.config["size"], "")
      location       = v.location
      content_type   = v.content_type
      used_by        = v.used_by
      project        = v.project
      remote         = v.remote
      creation_date  = v.creation_date
      last_used_date = v.last_used_date
    }
  }
}