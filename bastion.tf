# The free Developer tier can't cross peerings, so it sits in the workload spoke
# next to the VM. In production, one paid Bastion in the hub would serve all spokes.
resource "azurerm_bastion_host" "workload" {
  name                = "bas-workload-${var.environment}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  sku                 = "Developer"
  virtual_network_id  = module.spoke["workload"].id
  tags                = local.tags

  # Azure rejects Bastion while the network is still being updated.
  depends_on = [
    module.spoke,
    azurerm_virtual_network_peering.hub_to_spoke,
    azurerm_virtual_network_peering.spoke_to_hub,
  ]
}