# ---------------------------------------------------------------------------
# PARENT (root) module. It owns the resource group and wires the CHILD modules:
#   modules/network : VNet, subnets (for_each), NSG and rules (for_each)
#   modules/vm      : one VM per entry of var.vms (module-level for_each)
# ---------------------------------------------------------------------------

locals {
  # Prefix for every resource name, for example nextops-dev
  name_prefix = "${var.project}-${var.environment}"

  # Standard tags on every resource (merge() lets callers add extra tags)
  tags = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.extra_tags
  )

  # MAP of objects, consumed by a for_each inside the network module (one NSG rule per entry)
  nsg_rules = {
    allow-ssh = {
      priority               = 100
      direction              = "Inbound"
      access                 = "Allow"
      protocol               = "Tcp"
      destination_port_range = "22"
      source_address_prefix  = var.allowed_ssh_cidr
    }
    allow-app = {
      priority               = 110
      direction              = "Inbound"
      access                 = "Allow"
      protocol               = "Tcp"
      destination_port_range = tostring(var.app_port)
      source_address_prefix  = var.allowed_ssh_cidr
    }
  }
}

# One resource group per environment: easy to see costs and to delete everything at once
resource "azurerm_resource_group" "this" {
  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.tags
}

# CHILD module 1: network (VNet, subnets, NSG)
module "network" {
  source = "./modules/network"

  name_prefix         = local.name_prefix
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  address_space       = var.address_space
  subnets             = var.subnets
  nsg_rules           = local.nsg_rules
  tags                = local.tags
}

# CHILD module 2: virtual machines
module "vm" {
  source   = "./modules/vm"
  for_each = var.vms # one module instance per map entry: module.vm["web01"], module.vm["web02"]

  name                = "vm-${local.name_prefix}-${each.key}"
  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  subnet_id           = module.network.subnet_ids[each.value.subnet_key]
  size                = each.value.size
  os_disk_size_gb     = each.value.os_disk_size_gb
  public_ip_enabled   = each.value.public_ip_enabled
  admin_username      = var.admin_username
  ssh_public_key      = var.ssh_public_key

  # CUSTOM DATA: cloud-init rendered per VM and per environment, then base64 encoded.
  # It installs Java and creates the systemd service that the pipeline later restarts.
  custom_data = base64encode(templatefile("${path.module}/templates/cloud-init.yaml.tftpl", {
    environment    = var.environment
    vm_name        = each.key
    app_port       = var.app_port
    health_path    = var.health_path
    admin_username = var.admin_username
  }))

  tags = merge(local.tags, { role = each.key })
}
