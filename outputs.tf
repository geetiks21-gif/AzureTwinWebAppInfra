output "webapp_one_url" {
  value = "https://${azurerm_linux_web_app.webapp_one.default_hostname}"
}

output "webapp_two_url" {
  value = "https://${azurerm_linux_web_app.webapp_two.default_hostname}"
}

output "key_vault_name" {
  value = azurerm_key_vault.shared.name
}

output "resource_group_name" {
  value = var.resource_group_name
}
