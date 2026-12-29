resource "azurerm_resource_group" "shared" {
  name     = "rg-amanah-shared"
  location = var.location
  tags     = local.tags

  lifecycle {
    prevent_destroy = true
  }
}

module "acr" {
  source              = "../modules/acr"
  container_reg_name  = "amanahreg"
  resource_group_name = azurerm_resource_group.shared.name
  location            = var.location
  tags                = local.tags
}

module "dns" {
  source              = "../modules/dns"
  dns_zone_name       = "labs.hamzahrashid.co.uk"
  resource_group_name = azurerm_resource_group.shared.name
  tags                = local.tags
}

resource "azurerm_user_assigned_identity" "github_ci" {
  location            = azurerm_resource_group.shared.location
  name                = "id-github-ci-amanah"
  resource_group_name = azurerm_resource_group.shared.name
}

resource "azurerm_federated_identity_credential" "github_main" {
  name                      = "github_main"
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = "https://token.actions.githubusercontent.com"
  user_assigned_identity_id = azurerm_user_assigned_identity.github_ci.id
  subject                   = "repo:mhr185@151869403/amanah-volunteers@1487171843:ref:refs/heads/main"
}

resource "azurerm_role_assignment" "ci_acr_push" {
  scope                = module.acr.container_registry_id
  role_definition_name = "AcrPush"
  principal_id         = azurerm_user_assigned_identity.github_ci.principal_id
}