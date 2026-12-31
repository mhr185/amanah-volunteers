resource "azurerm_resource_group" "main" {
  name     = "rg-${local.name_suffix}"
  location = var.location
  tags     = local.tags
}

module "network" {
  source              = "./modules/network"
  name_suffix         = local.name_suffix
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.tags
  address_space       = ["10.1.0.0/16"]
  subnet_prefixes = {
    pg  = "10.1.0.0/24"
    aca = "10.1.1.0/24"
    pe  = "10.1.2.0/26"
    agw = "10.1.3.0/24"
  }
}

data "azurerm_container_registry" "main" {
  name                = "amanahreg"
  resource_group_name = "rg-amanah-shared"
}

data "azurerm_dns_zone" "labs" {
  name                = "labs.hamzahrashid.co.uk"
  resource_group_name = "rg-amanah-shared"
}

module "keyvault" {
  source              = "./modules/keyvault"
  name_suffix         = local.name_suffix
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tags                = local.tags
  admin_ip            = var.admin_ip
  subnet_id = {
    aca = module.network.subnet_ids["aca"]
    agw = module.network.subnet_ids["agw"]
  }
}

resource "azurerm_role_assignment" "key_vault_secrets_user_app" {
  scope                = module.keyvault.key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
}

resource "azurerm_role_assignment" "key_vault_secrets_user_agw" {
  scope                = module.keyvault.key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.agw.principal_id
}

resource "random_password" "pg_admin" {
  length           = 32
  special          = true
  override_special = "-_"
  min_upper        = 1
  min_lower        = 1
  min_numeric      = 1
  min_special      = 1
}

resource "random_password" "db_vikunja" {
  length           = 32
  special          = true
  override_special = "-_"
  min_upper        = 1
  min_lower        = 1
  min_numeric      = 1
  min_special      = 1
}

resource "random_password" "service_secret" {
  length  = 48
  special = false
}


resource "azurerm_key_vault_secret" "pg_admin_password" {
  name         = "pg-admin-password"
  value        = random_password.pg_admin.result
  key_vault_id = module.keyvault.key_vault_id
  depends_on   = [module.keyvault]
}

resource "azurerm_key_vault_secret" "vikunja_db_password" {
  name         = "vikunja-db-password"
  value        = random_password.db_vikunja.result
  key_vault_id = module.keyvault.key_vault_id
  depends_on   = [module.keyvault]
}

resource "azurerm_key_vault_secret" "service_secret" {
  name         = "service-secret"
  value        = random_password.service_secret.result
  key_vault_id = module.keyvault.key_vault_id
  depends_on   = [module.keyvault]
}

resource "azurerm_key_vault_secret" "smtp_password" {
  name         = "smtp-password"
  value        = var.smtp_password
  key_vault_id = module.keyvault.key_vault_id
  depends_on   = [module.keyvault]
}

moved {
  from = azurerm_key_vault.main
  to   = module.keyvault.azurerm_key_vault.main
}

moved {
  from = random_string.suffix
  to   = module.keyvault.random_string.suffix
}

moved {
  from = azurerm_role_assignment.key_vault_secrets_officer
  to   = module.keyvault.azurerm_role_assignment.key_vault_secrets_officer
}

moved {
  from = azurerm_role_assignment.key_vault_certificates_officer
  to   = module.keyvault.azurerm_role_assignment.key_vault_certificates_officer
}