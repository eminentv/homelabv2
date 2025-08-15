# modules/incus/storage/outputs.tf

output "pool_name" {
  description = "Name of the created storage pool"
  value       = incus_storage_pool.pool.name
}

output "pool_driver" {
  description = "Driver used for the storage pool"
  value       = incus_storage_pool.pool.driver
}

output "pool_project" {
  description = "Project the storage pool was created in"
  value       = incus_storage_pool.pool.project
}

output "pool_config" {
  description = "Final configuration of the storage pool"
  value       = incus_storage_pool.pool.config
  sensitive   = true
}

output "pool_status" {
  description = "Status of the storage pool"
  value       = incus_storage_pool.pool.status
}

output "pool_used_by" {
  description = "Resources using this storage pool"
  value       = incus_storage_pool.pool.used_by
}

output "cluster_targets" {
  description = "Map of cluster targets and their configurations"
  value = {
    for k, v in incus_storage_pool_target.targets : k => {
      name   = v.name
      config = v.config
    }
  }
  sensitive = true
}

output "pool_info" {
  description = "Complete pool information for consumption by other modules"
  value = {
    name         = incus_storage_pool.pool.name
    driver       = incus_storage_pool.pool.driver
    project      = incus_storage_pool.pool.project
    description  = incus_storage_pool.pool.description
    status       = incus_storage_pool.pool.status
    cluster_mode = length(var.cluster_targets) > 0
  }
}