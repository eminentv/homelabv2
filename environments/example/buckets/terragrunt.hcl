terraform {
  source = "../../../../modules/storage/buckets"
}

include "root" {
  path = find_in_parent_folders()
}

dependency "pools" {
  config_path = "../pools"
  
  mock_outputs = {
    pools = {
      main-ceph = { name = "main-ceph", driver = "ceph" }
    }
  }
}

inputs = {
  default_remote = "local"
  default_project = "dev"
  enable_s3_api = true
  
  default_config = {
    "user.managed_by" = "terragrunt"
    "user.environment" = "dev"
  }
  
  tags = {
    Environment = "dev"
    ManagedBy   = "terragrunt"
  }

  buckets = {
    # Application data buckets
    "app-backups" = {
      pool        = dependency.pools.outputs.pools["main-ceph"].name
      description = "Application backup storage"
      quota       = "50GiB"
      s3_credentials = {
        access_key = "dev-app-backups"
        secret_key = "dev-secret-key-123"  # Use proper secrets management
      }
      config = {
        "user.purpose" = "backups"
      }
    }
    
    "user-uploads" = {
      pool        = dependency.pools.outputs.pools["main-ceph"].name
      description = "User uploaded content"
      quota       = "100GiB"
      s3_credentials = {
        access_key = "dev-user-uploads"
        secret_key = "dev-uploads-secret-456"
      }
      config = {
        "user.public" = "true"
      }
    }
    
    "logs-archive" = {
      pool        = dependency.pools.outputs.pools["main-ceph"].name
      description = "Archived log files"
      quota       = "20GiB"
      config = {
        "user.retention" = "30d"
      }
    }
    
    # Development bucket
    "dev-testing" = {
      pool        = dependency.pools.outputs.pools["main-ceph"].name
      description = "Development and testing bucket"
      quota       = "10GiB"
      config = {
        "user.temporary" = "true"
      }
    }
  }
}