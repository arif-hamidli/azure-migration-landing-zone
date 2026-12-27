locals {
  management_subnet = cidrsubnet(var.hub_address_space, 8, 1)

  tags = {
    project     = "migration-landing-zone"
    environment = var.environment
    managed_by  = "terraform"
  }

  # Applied to every spoke subnet: SSH only from the hub and Bastion, nothing
  # else from inside the network. Azure's defaults already deny the internet.
  spoke_rules = [
    {
      name     = "allow-ssh-from-hub-management"
      priority = 100
      access   = "Allow"
      protocol = "Tcp"
      port     = "22"
      source   = local.management_subnet
    },
    {
      name     = "allow-ssh-from-bastion"
      priority = 110
      access   = "Allow"
      protocol = "Tcp"
      port     = "22"
      source   = "168.63.129.16/32"
    },
    {
      name     = "deny-other-vnet-inbound"
      priority = 4096
      access   = "Deny"
      protocol = "*"
      port     = "*"
      source   = "VirtualNetwork"
    },
  ]
}

resource "azurerm_resource_group" "network" {
  name     = "rg-network-${var.environment}"
  location = var.location
  tags     = local.tags
}

module "hub" {
  source = "./modules/vnet"

  name                = "hub-${var.environment}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  address_space       = var.hub_address_space
  subnets             = { management = local.management_subnet }
  tags                = local.tags
}

module "spoke" {
  source   = "./modules/vnet"
  for_each = var.spokes

  name                = "${each.key}-${var.environment}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  address_space       = each.value.address_space
  subnets             = each.value.subnets
  inbound_rules       = local.spoke_rules
  tags                = local.tags
}

# Peering works in one direction only, so every spoke needs a pair.
resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  for_each = var.spokes

  name                      = "peer-hub-to-${each.key}"
  resource_group_name       = azurerm_resource_group.network.name
  virtual_network_name      = module.hub.name
  remote_virtual_network_id = module.spoke[each.key].id
}

resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  for_each = var.spokes

  name                      = "peer-${each.key}-to-hub"
  resource_group_name       = azurerm_resource_group.network.name
  virtual_network_name      = module.spoke[each.key].name
  remote_virtual_network_id = module.hub.id
}
