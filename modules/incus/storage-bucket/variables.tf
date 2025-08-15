variable "buckets" {
  description = "Map of storage buckets to create"
  type = map(object({
    pool        = string
    description = optional(string, "")
    config      = optional(map(string), {})
    
    # Bucket-specific options
    location    = optional(string)
    quota       = optional(string)  # Size quota
    
    # Access configuration
    s3_credentials = optional(object({
      access_key = string
      secret_key = string
    }))
    
    # Content sourcing
    content_type = optional(string)  # "backup", "copy"
    source       = optional(string)  # Source bucket for copy
    backup_file  = optional(string)  # Path to backup file
    
    # Project and remote
    project = optional(string, "default")
    remote  = optional(string, "local")
  }))
  default = {}
}

variable "default_config" {
  description = "Default configuration for all buckets"
  type        = map(string)
  default     = {}
}

variable "default_remote" {
  description = "Default remote for bucket operations"
  type        = string
  default     = "local"
}

variable "default_project" {
  description = "Default project for bucket operations"  
  type        = string
  default     = "default"
}

variable "enable_s3_api" {
  description = "Enable S3 API for buckets by default"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to all buckets"
  type        = map(string)
  default     = {}
}