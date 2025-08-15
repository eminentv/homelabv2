# modules/incus/storage/variables.tf

variable "pool_name" {
  description = "Name of the storage pool"
  type        = string
  
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]*[a-z0-9]$|^[a-z0-9]$", var.pool_name))
    error_message = "Pool name must be lowercase alphanumeric with dashes, start and end with alphanumeric."
  }
}

variable "driver" {
  description = "Storage driver to use"
  type        = string
  
  validation {
    condition = contains([
      "zfs", "btrfs", "dir", "lvm", "ceph", "cephfs", 
      "cephobject", "powerflex"
    ], var.driver)
    error_message = "Driver must be one of: zfs, btrfs, dir, lvm, ceph, cephfs, cephobject, powerflex."
  }
}

variable "project" {
  description = "Incus project to create storage pool in"
  type        = string
  default     = "default"
}

variable "description" {
  description = "Description of the storage pool"
  type        = string
  default     = ""
}

variable "base_config" {
  description = "Base configuration options for all storage pools"
  type        = map(string)
  default     = {}
}

variable "driver_config" {
  description = "Driver-specific configuration options"
  type        = map(string)
  default     = {}
}

variable "custom_config" {
  description = "Custom configuration options (highest priority)"
  type        = map(string)
  default     = {}
}



variable "cluster_targets" {
  description = "Cluster member-specific storage configurations"
  type = map(object({
    config = map(string)
  }))
  default = {}
}

# Common driver configurations as locals for reuse
locals {
  # ZFS driver defaults
  zfs_defaults = {
    "zfs.pool_name" = var.pool_name
  }
  
  # Ceph driver defaults  
  ceph_defaults = {
    "ceph.cluster_name" = "ceph"
    "ceph.osd.pool_name" = var.pool_name
    "ceph.rbd.clone_copy" = "true"
  }
  
  # Btrfs driver defaults
  btrfs_defaults = {
    "btrfs.mount_options" = "user_subvol_rm_allowed"
  }
  
  # LVM driver defaults
  lvm_defaults = {
    "lvm.vg_name" = var.pool_name
    "lvm.thinpool_name" = "${var.pool_name}_thinpool"
  }
  
  # Directory driver defaults
  dir_defaults = {
    "source" = "/var/lib/incus/storage-pools/${var.pool_name}"
  }
}