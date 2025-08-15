terraform {
  source = "../../../../modules/storage/volumes"
}

include "root" {
  path = find_in_parent_folders()
}

dependency "pools" {
  config_path = "../pools"
  
  mock_outputs = {
    pools = {
      main-ceph = { name = "main-ceph", driver = "ceph" }
      vyos1-zfs = { name = "vyos1-zfs", driver = "zfs" }
      vyos2-zfs = { name = "vyos2-zfs", driver = "zfs" }
    }
  }
}

inputs = {
  default_remote = "local"
  default_project = "dev"
  
  # Common configuration for all volumes
  default_config = {
    "user.managed_by" = "terragrunt"
    "user.environment" = "dev"
  }
  
  tags = {
    Environment = "dev"
    ManagedBy   = "terragrunt"
  }

  volumes = {
    # Application data volumes on main cluster
    "app-data-postgres" = {
      pool        = dependency.pools.outputs.pools["main-ceph"].name
      size        = "20GiB"
      description = "PostgreSQL data volume"
      config = {
        "block.filesystem" = "ext4"
        "user.service"     = "postgresql"
      }
      snapshots = {
        daily = {
          name       = "daily-backup"
          expires_at = "7d"
        }
      }
    }
    
    "app-data-redis" = {
      pool        = dependency.pools.outputs.pools["main-ceph"].name
      size        = "5GiB"
      description = "Redis data volume"
      config = {
        "block.filesystem" = "ext4"
        "user.service"     = "redis"
      }
    }
    
    "shared-media" = {
      pool        = dependency.pools.outputs.pools["main-ceph"].name
      size        = "100GiB"
      description = "Shared media storage"
      config = {
        "block.filesystem" = "ext4"
        "user.shared"      = "true"
      }
    }
    
    # VyOS configuration backups
    "vyos1-config-backup" = {
      pool        = dependency.pools.outputs.pools["vyos1-zfs"].name
      size        = "1GiB"
      description = "VyOS 1 configuration backup"
      remote      = "vyos1"
      config = {
        "user.service" = "vyos-backup"
      }
    }
    
    "vyos2-config-backup" = {
      pool        = dependency.pools.outputs.pools["vyos2-zfs"].name
      size        = "1GiB"
      description = "VyOS 2 configuration backup"
      remote      = "vyos2"
      config = {
        "user.service" = "vyos-backup"
      }
    }
    
    # Development volumes
    "dev-scratch" = {
      pool        = dependency.pools.outputs.pools["main-ceph"].name
      size        = "10GiB"
      description = "Development scratch space"
      config = {
        "block.filesystem" = "ext4"
        "user.purpose"     = "development"
      }
    }
  }
}