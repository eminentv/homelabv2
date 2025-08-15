# modules/incus/storage/main.tf

terraform {
  required_providers {
    incus = {
      source  = "lxc/incus"
      version = "~> 0.1.0"
    }
  }
}

# Storage pool resource
resource "incus_storage_pool" "pool" {
  name        = var.pool_name
  driver      = var.driver
  project     = var.project
  description = var.description
  
  # Basic configuration
  config = merge(
    var.base_config,
    var.driver_config,
    var.custom_config
  )



  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      # Ignore changes to config that might be managed externally
      config["volatile.initial_source"],
      config["volatile.uuid"],
    ]
  }
}

# Storage pool targets for clustering
resource "incus_storage_pool_target" "targets" {
  for_each = var.cluster_targets

  pool_name = incus_storage_pool.pool.name
  name      = each.key
  config    = each.value.config
  
  depends_on = [incus_storage_pool.pool]
}