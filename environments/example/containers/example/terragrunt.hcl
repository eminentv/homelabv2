# Web application container deployment
include "root" {
  path = find_in_parent_folders()
}

include "env" {
  path   = find_in_parent_folders("terragrunt.hcl")
  expose = true
}

terraform {
  source = "${get_repo_root()}/modules/incus/container"
}

dependency "project" {
  config_path = "../../projects"
}

dependency "network_profile" {
  config_path = "../../profiles/network"
}

dependency "web_service_profile" {
  config_path = "../../profiles/service/web"
}

dependency "web_app_profile" {
  config_path = "../../profiles/machine/web-app"
}

locals {
  app_name = "web-app"
  
  # Cloud-init configuration
  cloud_init = templatefile("${get_terragrunt_dir()}/config/cloud-init.yaml", {
    hostname        = local.app_name
    environment     = include.env.inputs.environment
    git_repo_url    = "https://github.com/homelab/web-app.git"
    mgmt_bootstrap  = true
  })
  
  # mgmt configuration
  mgmt_config = templatefile("${get_terragrunt_dir()}/config/app.mcl", {
    app_name     = local.app_name
    environment  = include.env.inputs.environment
    service_port = 3000
    health_path  = "/health"
  })
}

inputs = {
  project_name     = dependency.project.outputs.project_name
  container_name   = local.app_name
  image            = "ubuntu/22.04"
  
  # Profile stacking (order matters!)
  network_profiles         = [dependency.network_profile.outputs.profile_name]
  service_profiles        = [dependency.web_service_profile.outputs.profile_name]
  device_profiles         = []
  machine_specific_profile = dependency.web_app_profile.outputs.profile_name
  
  # Configuration
  cloud_init_config = local.cloud_init
  mgmt_config      = local.mgmt_config
  
  config = {
    "security.nesting"    = "true"
    "security.privileged" = "false"
    "limits.cpu"         = "2"
    "limits.memory"      = "2GB"
  }
  
  auto_start = true
}