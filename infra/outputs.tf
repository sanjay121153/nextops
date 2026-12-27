# Outputs of the root module. They are printed at the end of terraform apply and are handy for finding the VM IPs.

output "resource_group_name" {
  value = azurerm_resource_group.this.name
}

output "vm_private_ips" {
  description = "Private IP of every VM, keyed by VM short name."
  value       = { for k, m in module.vm : k => m.private_ip_address }
}

output "vm_public_ips" {
  description = "Public IP of every VM that has one, keyed by VM short name."
  value       = { for k, m in module.vm : k => m.public_ip_address }
}
