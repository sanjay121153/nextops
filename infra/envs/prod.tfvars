# Parameters for the PROD environment. Edit allowed_ssh_cidr (your public IP) before the first run.
environment      = "prod"
location         = "centralindia"
address_space    = ["10.30.0.0/16"]
allowed_ssh_cidr = "CHANGE_ME/32"

subnets = {
  web = { address_prefixes = ["10.30.1.0/24"] }
}

# Two VMs so the pipeline can do a rolling deployment (one VM at a time)
vms = {
  web01 = { size = "Standard_B2s", subnet_key = "web" }
  web02 = { size = "Standard_B2s", subnet_key = "web" }
}
