variable "project_name" {
  description = "Name of the Incus project"
  type        = string
}

variable "description" {
  description = "Project description"
  type        = string
  default     = ""
}

variable "instance_limit" {
  description = "Maximum number of instances"
  type        = string
  default     = "50"
}

variable "memory_limit" {
  description = "Memory limit for project"
  type        = string
  default     = "50GB"
}

variable "cpu_limit" {
  description = "CPU limit for project"
  type        = string
  default     = "20"
}

variable "network_config" {
  description = "Network configuration"
  type = object({
    ipv4_address = string
  })
}