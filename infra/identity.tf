resource "azurerm_user_assigned_identity" "app" {
  location            = azurerm_resource_group.main.location
  name                = "id-app-${local.name_suffix}"
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.tags
}

resource "azurerm_role_assignment" "app_acr_pull" {
  scope                = data.azurerm_container_registry.main.id
  role_definition_name = "Acrpull"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
}

resource "azurerm_user_assigned_identity" "agw" {
  location            = azurerm_resource_group.main.location
  name                = "id-agw-${local.name_suffix}"
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.tags
}

