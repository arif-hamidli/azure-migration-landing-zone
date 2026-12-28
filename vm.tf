resource "azurerm_network_interface" "app" {
  name                = "nic-app-${var.environment}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  tags                = local.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = module.spoke["workload"].subnet_ids["app"]
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "app" {
  name                  = "vm-app-${var.environment}"
  location              = azurerm_resource_group.network.location
  resource_group_name   = azurerm_resource_group.network.name
  size                  = "Standard_B2ats_v2"
  network_interface_ids = [azurerm_network_interface.app.id]
  tags                  = local.tags

  admin_username                  = "azureuser"
  disable_password_authentication = true

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("${path.module}/admin.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}