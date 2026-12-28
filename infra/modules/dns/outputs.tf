output "dns_zone_id" {
  value = azurerm_dns_zone.labs.id
}

output "dns_zone_name" {
  value = azurerm_dns_zone.labs.name
}

output "dns_zone_name_servers" {
  value = azurerm_dns_zone.labs.name_servers
}