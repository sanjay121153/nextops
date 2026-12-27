# Outputs of the vm child module. The root module collects them into maps keyed by VM short name.

output "id" {
  value = azurerm_linux_virtual_machine.this.id
}

output "private_ip_address" {
  value = azurerm_network_interface.this.private_ip_address
}

output "public_ip_address" {
  value = one(azurerm_public_ip.this[*].ip_address)
}

output "principal_id" {
  description = "Managed identity principal id (use it to grant the VM access to Key Vault, Storage and so on)."
  value       = azurerm_linux_virtual_machine.this.identity[0].principal_id
}
