
resource "azurerm_virtual_network" "main" {
  name                = "vnet-${local.name_suffix}"
  location            = azurerm_resource_group.rg-prod.location
  resource_group_name = azurerm_resource_group.rg-prod.name
  address_space       = ["10.1.0.0/16"]
  tags                = local.tags

}
resource "azurerm_subnet" "pg" {
  name                            = "snet-pg-${local.name_suffix}"
  resource_group_name             = azurerm_resource_group.rg-prod.name
  virtual_network_name            = azurerm_virtual_network.main.name
  address_prefixes                = ["10.1.0.0/24"]
  default_outbound_access_enabled = false
  service_endpoints               = ["Microsoft.Storage"]

  delegation {
    name = "pgsql"

    service_delegation {
      name = "Microsoft.DBforPostgreSQL/flexibleServers"
    }
  }
}

resource "azurerm_subnet" "aca" {
  name                            = "snet-aca-${local.name_suffix}"
  resource_group_name             = azurerm_resource_group.rg-prod.name
  virtual_network_name            = azurerm_virtual_network.main.name
  address_prefixes                = ["10.1.1.0/24"]
  default_outbound_access_enabled = false
  service_endpoints               = ["Microsoft.Storage", "Microsoft.KeyVault"]

  delegation {
    name = "aca"

    service_delegation {
      name = "Microsoft.App/environments"
    }
  }
}

resource "azurerm_subnet" "pe" {
  name                            = "snet-pe-${local.name_suffix}"
  resource_group_name             = azurerm_resource_group.rg-prod.name
  virtual_network_name            = azurerm_virtual_network.main.name
  address_prefixes                = ["10.1.2.0/26"]
  default_outbound_access_enabled = false

}

resource "azurerm_subnet" "agw" {
  name                            = "snet-agw-${local.name_suffix}"
  resource_group_name             = azurerm_resource_group.rg-prod.name
  virtual_network_name            = azurerm_virtual_network.main.name
  address_prefixes                = ["10.1.3.0/24"]
  default_outbound_access_enabled = true
  service_endpoints               = ["Microsoft.KeyVault"]
}