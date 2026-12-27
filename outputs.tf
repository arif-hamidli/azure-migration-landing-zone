output "hub_vnet_name" {
  description = "Name of the hub network."
  value       = module.hub.name
}

output "spoke_vnet_names" {
  description = "Spoke network names, keyed by spoke."
  value       = { for key, spoke in module.spoke : key => spoke.name }
}

output "spoke_subnet_ids" {
  description = "Subnet IDs, keyed by spoke and subnet. Stage 2 places VMs here."
  value       = { for key, spoke in module.spoke : key => spoke.subnet_ids }
}
