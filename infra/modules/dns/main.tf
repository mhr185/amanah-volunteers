resource "azurerm_dns_zone" "labs" {
  name                = var.dns_zone_name
  resource_group_name = var.resource_group_name
  tags                = var.tags

  lifecycle {
    prevent_destroy = true
  }

}