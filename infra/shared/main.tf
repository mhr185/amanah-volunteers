resource "azurerm_resource_group" "shared" {
  name     = "rg-amanah-shared"
  location = var.location
  tags     = local.tags

  lifecycle {
    prevent_destroy = true
  }
}

