resource "azurerm_resource_group" "shared" {
  name     = "rg-amanah-shared"
  location = var.location
  tags     = local.tags

  lifecycle {
    prevent_destroy = true
  }
}

module "acr" {
  source = "../modules/acr"
  container_reg_name = "amanahreg"
  resource_group_name = azurerm_resource_group.shared.name
  location = var.location
  tags = local.tags
}

module "dns" {
  source = "../modules/dns"
  dns_zone_name = "labs.hamzahrashid.co.uk"
  resource_group_name = azurerm_resource_group.shared.name
  tags = local.tags
}
