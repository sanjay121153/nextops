# Parameters for the QA environment. Edit allowed_ssh_cidr (your public IP) before the first run.
environment      = "qa"
location         = "centralindia"
address_space    = ["10.20.0.0/16"]
allowed_ssh_cidr = "CHANGE_ME/32"

subnets = {
  web = { address_prefixes = ["10.20.1.0/24"] }
}

vms = {
  web01 = { size = "Standard_B2s", subnet_key = "web" }
}
