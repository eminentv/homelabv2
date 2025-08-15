variable "project_name" {
  description = "Incus project name"
  type        = string
}

variable "profile_name" {
  description = "Profile name"
  type        = string
}

variable "config" {
  description = "Profile configuration"
  type        = map(string)
  default     = {}
}

variable "devices" {
  description = "Profile devices"
  type = list(object({
    name = string
    type = string
    properties = map(string)
  }))
  default = []
}