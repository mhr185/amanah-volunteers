locals {
  name_suffix = "${var.project}-${var.env}"
  tags = {
    environment = var.env
    owner       = "Hamzah"
    project     = var.project
  }
}

resource "azurerm_resource_group" "rg-prod" {
  name     = "rg-${local.name_suffix}"
  location = var.location
  tags     = local.tags
}

module "network" {
  source              = "./modules/network"
  name_suffix         = local.name_suffix
  location            = azurerm_resource_group.rg-prod.location
  resource_group_name = azurerm_resource_group.rg-prod.name
  tags                = local.tags
  address_space       = ["10.1.0.0/16"]
  subnet_prefixes = {
    pg  = "10.1.0.0/24"
    aca = "10.1.1.0/24"
    pe  = "10.1.2.0/26"
    agw = "10.1.3.0/24"
  }
}
