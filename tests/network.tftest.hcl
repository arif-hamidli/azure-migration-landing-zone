# The provider is mocked, so these tests need no Azure account and cost nothing.
mock_provider "azurerm" {}

run "default_network" {
  command = plan

  assert {
    condition     = output.hub_vnet_name == "vnet-hub-dev"
    error_message = "Unexpected hub network name."
  }

  assert {
    condition     = output.spoke_vnet_names["workload"] == "vnet-workload-dev"
    error_message = "Unexpected spoke network name."
  }

  assert {
    condition     = output.spoke_vnet_names["shared"] == "vnet-shared-dev"
    error_message = "Unexpected spoke network name."
  }
}

run "every_spoke_is_peered_both_ways" {
  command = plan

  assert {
    condition     = length(setsubtract(keys(var.spokes), keys(azurerm_virtual_network_peering.hub_to_spoke))) == 0
    error_message = "A spoke has no peering from the hub."
  }

  assert {
    condition     = length(setsubtract(keys(var.spokes), keys(azurerm_virtual_network_peering.spoke_to_hub))) == 0
    error_message = "A spoke has no peering back to the hub."
  }
}

run "rejects_unknown_environment" {
  command = plan

  variables {
    environment = "production"
  }

  expect_failures = [var.environment]
}
