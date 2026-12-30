output "subnet_ids" {
value = {
    aca = azurerm_subnet.aca.id
    agw = azurerm_subnet.agw.id
    pg = azurerm_subnet.pg.id
    pe = azurerm_subnet.pe.id
} 
}