variable "volumes" {
  description = "Map of storage volumes to create"
  type = map(object({
    pool        = string
    type        = optional(string, "custom")
    size        = optional(string)
    config      = optional(map(string), {})
    description = optional(string, "")
    target      = optional(string)
    
    # Content sourcing options
    content_type = optional(string)  # "backup", "copy", "migration"
    source       = optional(string)  # Source volume/snapshot for copy
    backup_file  = optional(string)  # Path to backup file
    
    # Snapshot configuration
    snapshots = optional(map(object({
      name        = string
      stateful    = optional(bool, false)
      expires_at  = optional(string)
    })), {})
    
    # Project and remote
    project = optional(string, "default")
    remote  = optional(string, "local")
  }))
  default = {}
}

variable "default_config" {
  description = "Default configuration for all volumes"
  type        = map(string)
  default     = {}
}

variable "default_remote" {
  description = "Default remote for volume operations"
  type        = string
  default     = "local"
}

variable "default_project" {
  description = "Default project for volume operations"
  type        = string
  default     = "default"
}

variable "tags" {
  description = "Tags to apply to all volumes"
  type        = map(string)
  default     = {}
}