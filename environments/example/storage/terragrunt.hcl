# environments/prod/storage/ceph-main/terragrunt.hcl
# Main cluster Ceph storage pool

include "root" {
  path = find_in_parent_folders()
}

include "common" {
  path = find_in_parent_folders("common/storage.hcl")
}

terraform {
  source = "${get_repo_root()}/modules/incus/storage"
}

dependency "ceph_cluster" {
  config_path = "../ceph-cluster"
  mock_outputs = {
    cluster_name = "main-ceph"
    monitors     = ["10.0.1.10:6789", "10.0.1.11:6789", "10.0.1.12:6789"]
    admin_key    = "mock-admin-key"
  }
}

inputs = {
  pool_name   = "ceph-main"
  driver      = "ceph"
  project     = "default"
  description = "Main cluster Ceph RBD storage pool"
  
  driver_config = {
    "ceph.cluster_name"     = dependency.ceph_cluster.outputs.cluster_name
    "ceph.osd.pool_name"    = "incus-pool"
    "ceph.rbd.clone_copy"   = "true"
    "ceph.rbd.features"     = "layering,exclusive-lock,object-map,fast-diff,deep-flatten"
    "ceph.user.name"        = "incus"
    "volatile.ceph.admin"   = dependency.ceph_cluster.outputs.admin_key
  }
  
  cluster_targets = {
    "node01" = {
      config = {
        "source" = "node01"
      }
    }
    "node02" = {
      config = {
        "source" = "node02"  
      }
    }
    "node03" = {
      config = {
        "source" = "node03"
      }
    }
  }
}

---

# environments/prod/storage/vyos-cluster1/terragrunt.hcl
# VyOS cluster 1 local storage

include "root" {
  path = find_in_parent_folders()
}

include "common" {
  path = find_in_parent_folders("common/storage.hcl")
}

terraform {
  source = "${get_repo_root()}/modules/incus/storage"
}

inputs = {
  pool_name   = "local-vyos1"
  driver      = "zfs"
  project     = "network"
  description = "VyOS cluster 1 local ZFS storage"
  
  driver_config = {
    "zfs.pool_name"     = "tank"
    "source"            = "tank/incus"
    "zfs.clone_copy"    = "true"
    "volume.zfs.remove_snapshots" = "true"
    "volume.zfs.use_refquota"     = "true"
  }
  
  cluster_targets = {
    "vyos1-node01" = {
      config = {
        "source" = "tank/incus/vyos1-node01"
      }
    }
    "vyos1-node02" = {
      config = {
        "source" = "tank/incus/vyos1-node02"
      }
    }
  }
}

---

# environments/prod/storage/pools/shared-storage/terragrunt.hcl
# Cross-cluster shared storage access

include "root" {
  path = find_in_parent_folders()
}

include "common" {
  path = find_in_parent_folders("common/storage-pools.hcl")
}

terraform {
  source = "${get_repo_root()}/modules/incus/storage"
}

inputs = {
  pool_name   = "shared-storage"
  driver      = "ceph"
  project     = "network"
  description = "Shared storage accessible across clusters"
  
  driver_config = {
    "ceph.cluster_name"     = "main-ceph"
    "ceph.osd.pool_name"    = "shared-pool"
    "ceph.user.name"        = "shared-user"
  }
  
  cluster_targets = {
    "main-node01" = {
      config = {
        "source" = "main-cluster/shared"
      }
    }
    "vyos1-node01" = {
      config = {
        "source" = "vyos1-cluster/shared"
      }
    }
  }
}

---

# environments/dev/storage/pools/local-dev/terragrunt.hcl  
# Development environment local storage

include "root" {
  path = find_in_parent_folders()
}

include "common" {
  path = find_in_parent_folders("common/storage-pools.hcl")
}

terraform {
  source = "${get_repo_root()}/modules/incus/storage"
}

inputs = {
  pool_name   = "local-dev"
  driver      = "dir"
  project     = "dev"
  description = "Development environment directory storage"
  
  driver_config = {
    "source" = "/var/lib/incus/storage-pools/dev"
  }
}

---

# common/storage-pools.hcl
# Common storage configuration

locals {
  # Common storage configurations
  storage_config = {
    # Performance tuning
    "volume.block.filesystem" = "ext4"
    "volume.block.mount_options" = "discard"
    
    # Security
    "security.shared" = "false"
    "security.shifted" = "false"
  }
  
  # Environment-specific configs
  env_config = get_env("ENVIRONMENT", "dev") == "prod" ? {
    "rsync.bwlimit" = "0"  # No bandwidth limit in prod
  } : {
    "rsync.bwlimit" = "10000"  # 10MB/s limit in dev
  }
}

inputs = {
  base_config = merge(
    local.storage_config,
    local.env_config
  )
}