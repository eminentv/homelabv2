# Root Terragrunt configuration
locals {
  # Parse common variables
  common_vars = yamldecode(file("${get_terragrunt_dir()}/common/variables.yaml"))
  
  # Backblaze B2 configuration
  backend_config = {
    bucket     = local.common_vars.state_bucket
    key        = "${path_relative_to_include()}/terraform.tfstate"
    region     = local.common_vars.b2_region
    access_key = get_env("B2_ACCESS_KEY_ID")
    secret_key = get_env("B2_SECRET_ACCESS_KEY")
  }
}

# Generate backend configuration
generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents = templatefile("${get_terragrunt_dir()}/common/backend.hcl", local.backend_config)
}

# Generate provider configuration
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = file("${get_terragrunt_dir()}/common/provider.hcl")
}

# Remote state configuration
remote_state {
  backend = "s3"
  config = {
    bucket                      = local.common_vars.state_bucket
    key                         = "${path_relative_to_include()}/terraform.tfstate"
    region                      = local.common_vars.b2_region
    endpoint                    = "s3.${local.common_vars.b2_region}.backblazeb2.com"
    access_key                  = get_env("B2_ACCESS_KEY_ID")
    secret_key                  = get_env("B2_SECRET_ACCESS_KEY")
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    force_path_style           = true
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite"
  }
}