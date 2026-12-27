# Inputs of the vm child module.

variable "name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "size" {
  type = string
}

variable "os_disk_size_gb" {
  type    = number
  default = 30
}

variable "public_ip_enabled" {
  type    = bool
  default = true
}

variable "admin_username" {
  type = string
}

variable "ssh_public_key" {
  type = string
}

variable "custom_data" {
  description = "Base64 encoded cloud-init content."
  type        = string
  default     = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
