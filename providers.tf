# The subscription ID is read from the ARM_SUBSCRIPTION_ID environment variable,
# so it never ends up in the repository.
provider "azurerm" {
  # azurerm v5 registers no resource providers by default.
  # List only the ones this project uses.
  resource_providers_to_register = ["Microsoft.Compute", "Microsoft.Network"]

  features {}
}
