variable "project_name" {
  description = "Incus project name"
  type        = string
}

variable "container_name" {
  description = "Container name"
  type        = string
}

variable "image" {
  description = "Container image"
  type        = string
  default     = "ubuntu/22.04"
}

variable "network_profiles" {
  description = "Network profiles to apply"
  type        = list(string)
  default     = []
}

variable "service_profiles" {
  description = "Service profiles to apply"
  type        = list(string)
  default     = []
}

variable "device_profiles" {
  description = "Device profiles to apply"
  type        = list(string)
  default     = []
}

variable "machine_specific_profile" {
  description = "Machine-specific profile"
  type        = string
  default     = null
}

variable "config" {
  description = "Container configuration"
  type        = map(string)
  default     = {}
}

variable "cloud_init_config" {
  description = "Cloud-init user data"
  type        = string
  default     = null
}

variable "mgmt_config" {
  description = "mgmt configuration content"
  type        = string
  default     = null
}

variable "auto_start" {
  description = "Auto-start container"
  type        = bool
  default     = true
}