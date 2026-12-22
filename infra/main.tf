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