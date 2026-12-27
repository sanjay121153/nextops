# Outputs of the network child module. The root module uses subnet_ids to place VMs in the right subnet.

output "vnet_id" {
  value = azurerm_virtual_network.this.id
}

output "subnet_ids" {
  description = "Map of subnet name to subnet id."
  value       = { for name, subnet in azurerm_subnet.this : name => subnet.id }
}
