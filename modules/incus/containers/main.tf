# Incus container module
resource "incus_instance" "this" {
  project = var.project_name
  name    = var.container_name
  image   = var.image
  type    = "container"
  
  # Apply profiles in order: default -> network -> service -> device -> machine-specific
  profiles = concat(
    ["default"],
    var.network_profiles,
    var.service_profiles,
    var.device_profiles,
    var.machine_specific_profile != null ? [var.machine_specific_profile] : []
  )
  
  config = var.config
  
  # Cloud-init configuration
  dynamic "file" {
    for_each = var.cloud_init_config != null ? [1] : []
    content {
      content             = var.cloud_init_config
      target_path         = "/var/lib/cloud/seed/nocloud-net/user-data"
      create_directories  = true
    }
  }
  
  # mgmt configuration
  dynamic "file" {
    for_each = var.mgmt_config != null ? [1] : []
    content {
      content             = var.mgmt_config
      target_path         = "/etc/mgmt/main.mcl"
      create_directories  = true
    }
  }
  
  running = var.auto_start
}