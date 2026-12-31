output "key_vault_id" {
  value = azurerm_key_vault.main.id
}

output "secrets_officer_role_assignment_id" {
  value = azurerm_role_assignment.key_vault_secrets_officer.id
}