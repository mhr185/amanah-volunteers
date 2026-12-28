resource "azurerm_dns_zone" "labs" {
  name                = "labs.hamzahrashid.co.uk"
  resource_group_name = var.resource_group_name
  tags                = var.tags

  lifecycle {
    prevent_destroy = true
  }

}