# Parameters for the DEV environment. Edit allowed_ssh_cidr (your public IP) before the first run.
environment      = "dev"
location         = "centralindia"
address_space    = ["10.10.0.0/16"]
allowed_ssh_cidr = "CHANGE_ME/32" # your public IP, for example 203.0.113.10/32

subnets = {
  web = { address_prefixes = ["10.10.1.0/24"] }
}

vms = {
  web01 = { size = "Standard_B2s", subnet_key = "web" }
}
