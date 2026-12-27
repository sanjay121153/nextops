# ---------------------------------------------------------------------------
# INPUT VARIABLES of the PARENT (root) module.
# Values come from infra/envs/<env>.tfvars (one file per environment) and from the pipeline
# (TF_VAR_ssh_public_key). Nothing secret is stored in these files.
# ---------------------------------------------------------------------------

variable "environment" {
  description = "Environment name. Used in resource names and tags."
  type        = string

  # Stops typos such as 'production' from creating a differently named environment.
  validation {
    condition     = contains(["dev", "qa", "prod"], var.environment)
    error_message = "environment must be one of: dev, qa, prod."
  }
}

variable "project" {
  description = "Short project name used as a prefix in resource names."
  type        = string
  default     = "nextops"
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "centralindia"
}

variable "address_space" {
  description = "VNet address space. Must not overlap with other environments or on-premises."
  type        = list(string)
}

# CUSTOM TYPE: a map of objects. The map key becomes the subnet name (used by for_each).
variable "subnets" {
  description = "Subnets to create, keyed by subnet name."
  type = map(object({
    address_prefixes = list(string)
  }))
}

# CUSTOM TYPE with optional attributes and defaults. The map key becomes the VM name suffix.
variable "vms" {
  description = "Virtual machines to create, keyed by short name (for example web01)."
  type = map(object({
    size              = string
    subnet_key        = string
    os_disk_size_gb   = optional(number, 30)
    public_ip_enabled = optional(bool, true)
  }))
}

variable "app_port" {
  description = "TCP port the nextops application listens on (also opened in the NSG)."
  type        = number
  default     = 8080
}

variable "health_path" {
  description = "URL path the deployment smoke test calls. It must return HTTP 200 when the app is healthy."
  type        = string
  default     = "/actuator/health"
}

variable "admin_username" {
  description = "Linux admin user. The Azure DevOps agent and the app run as this user."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key content for the admin user. Passed by the pipeline as TF_VAR_ssh_public_key."
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "Source CIDR allowed to reach SSH (22) and the app port. Use your own public IP, for example 203.0.113.10/32."
  type        = string
}

variable "extra_tags" {
  description = "Additional tags merged into the standard tags."
  type        = map(string)
  default     = {}
}
