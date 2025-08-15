# Incus profile module for reusable configurations
resource "incus_profile" "this" {
  project = var.project_name
  name    = var.profile_name
  
  config = var.config
  
  dynamic "device" {
    for_each = var.devices
    content {
      name = device.value.name
      type = device.value.type
      properties = device.value.properties
    }
  }
}