resource "azurerm_resource_group" "main" {
  name     = "rg-${local.name_suffix}"
  location = var.location
  tags     = local.tags
}

module "network" {
  source              = "./modules/network"
  name_suffix         = local.name_suffix
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.tags
  address_space       = ["10.1.0.0/16"]
  subnet_prefixes = {
    pg  = "10.1.0.0/24"
    aca = "10.1.1.0/24"
    pe  = "10.1.2.0/26"
    agw = "10.1.3.0/24"
  }
}

data "azurerm_container_registry" "main" {
  name                = "amanahreg"
  resource_group_name = "rg-amanah-shared"
}

data "azurerm_dns_zone" "labs" {
  name                = "labs.hamzahrashid.co.uk"
  resource_group_name = "rg-amanah-shared"
}
