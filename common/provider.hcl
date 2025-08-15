terraform {
  required_providers {
    incus = {
      source  = "lxc/incus"
      version = "~> 0.1.0"
    }
  }
  required_version = ">= 1.6"
}

provider "incus" {
  # Configuration will be inherited from environment
  generate_client_certificates = true
  accept_remote_certificate    = true
}