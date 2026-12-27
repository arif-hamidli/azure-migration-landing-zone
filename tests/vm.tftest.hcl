mock_provider "azurerm" {}

run "vm_is_private_and_key_only" {
  command = plan

  assert {
    condition     = alltrue([for ip in azurerm_network_interface.app.ip_configuration : ip.public_ip_address_id == null])
    error_message = "The VM must not have a public IP."
  }

  assert {
    condition     = azurerm_linux_virtual_machine.app.disable_password_authentication == true
    error_message = "Password login must be disabled."
  }
}


run "bastion_uses_free_tier" {
  command = plan

  assert {
    condition     = azurerm_bastion_host.workload.sku == "Developer"
    error_message = "Bastion must use the free Developer tier."
  }
}