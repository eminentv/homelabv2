output "volumes" {
  description = "Information about created storage volumes"
  value       = local.volume_info
}

output "volume_names" {
  description = "List of created volume names"
  value       = [for v in incus_storage_volume.volumes : v.name]
}

output "volumes_by_pool" {
  description = "Volumes grouped by storage pool"
  value = {
    for pool in distinct([for v in local.volume_info : v.pool]) : pool => {
      for k, v in local.volume_info : k => v if v.pool == pool
    }
  }
}

output "snapshots" {
  description = "Information about created snapshots"
  value = {
    for k, v in incus_storage_volume_snapshot.snapshots : k => {
      name        = v.name
      volume_name = v.volume_name
      pool        = v.pool
      stateful    = v.stateful
      expires_at  = v.expires_at
      created_at  = v.created_at
    }
  }
}

output "volume_paths" {
  description = "Map of volume names to their full resource identifiers"
  value = {
    for k, v in incus_storage_volume.volumes : k => "${v.remote}:${v.project}:${v.pool}/${v.name}"
  }
}