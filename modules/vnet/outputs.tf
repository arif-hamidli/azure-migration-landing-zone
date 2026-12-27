output "id" {
  description = "Network ID."
  value       = azurerm_virtual_network.this.id
}

output "name" {
  description = "Network name."
  value       = azurerm_virtual_network.this.name
}

output "subnet_ids" {
  description = "Subnet IDs, keyed by subnet name."
  value       = { for key, subnet in azurerm_subnet.this : key => subnet.id }
}
