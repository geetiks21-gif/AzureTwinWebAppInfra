resource "azurerm_key_vault" "shared" {
  name                       = var.key_vault_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = var.key_vault_sku
  soft_delete_retention_days = 7
  purge_protection_enabled   = false # flip to true for a real/production vault

  tags = {
    environment = var.environment
    owner       = var.owner
  }
}

# The deployer (the identity running Terraform) needs full access to manage secrets.
resource "azurerm_key_vault_access_policy" "deployer" {
  key_vault_id = azurerm_key_vault.shared.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = data.azurerm_client_config.current.object_id

  secret_permissions = ["Get", "List", "Set", "Delete", "Purge", "Recover"]
}

resource "azurerm_key_vault_secret" "sample" {
  name         = "sample-connection-string"
  value        = "replace-with-a-real-secret-value"
  key_vault_id = azurerm_key_vault.shared.id

  depends_on = [azurerm_key_vault_access_policy.deployer]
}

# ---- keypermission: grant each web app's managed identity read access to the vault ----

resource "azurerm_key_vault_access_policy" "webapp_one" {
  key_vault_id = azurerm_key_vault.shared.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = azurerm_linux_web_app.webapp_one.identity[0].principal_id

  secret_permissions = ["Get", "List"]
}

resource "azurerm_key_vault_access_policy" "webapp_two" {
  key_vault_id = azurerm_key_vault.shared.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = azurerm_linux_web_app.webapp_two.identity[0].principal_id

  secret_permissions = ["Get", "List"]
}
