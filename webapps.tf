#======================== Service Plan + Web App 1 ========================

resource "azurerm_service_plan" "one" {
  name                = var.service_plan_one_name
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = "Linux"
  sku_name            = var.service_plan_one_sku

  tags = {
    environment = var.environment
    owner       = var.owner
  }
}

resource "azurerm_linux_web_app" "webapp_one" {
  name                = var.webapp_one_name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.one.id

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on = true

    application_stack {
      dotnet_version = "8.0"
    }

    # ---- whitelisting ----
    dynamic "ip_restriction" {
      for_each = var.whitelisted_ips
      content {
        name       = ip_restriction.value.name
        ip_address = ip_restriction.value.ip_address
        priority   = ip_restriction.value.priority
        action     = "Allow"
      }
    }
  }

  app_settings = {
    "SAMPLE_SECRET" = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.sample.versionless_id})"
    # ---- URL pointing: webapp_one points at webapp_two ----
    "PEER_SERVICE_URL" = "https://${var.webapp_two_name}.azurewebsites.net"
  }

  tags = {
    environment = var.environment
    owner       = var.owner
  }
}

#======================== Service Plan + Web App 2 ========================

resource "azurerm_service_plan" "two" {
  name                = var.service_plan_two_name
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = "Linux"
  sku_name            = var.service_plan_two_sku

  tags = {
    environment = var.environment
    owner       = var.owner
  }
}

resource "azurerm_linux_web_app" "webapp_two" {
  name                = var.webapp_two_name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.two.id

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on = true

    application_stack {
      dotnet_version = "8.0"
    }

    # ---- whitelisting ----
    dynamic "ip_restriction" {
      for_each = var.whitelisted_ips
      content {
        name       = ip_restriction.value.name
        ip_address = ip_restriction.value.ip_address
        priority   = ip_restriction.value.priority
        action     = "Allow"
      }
    }
  }

  app_settings = {
    "SAMPLE_SECRET" = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault_secret.sample.versionless_id})"
    # ---- URL pointing: webapp_two points at webapp_one ----
    "PEER_SERVICE_URL" = "https://${var.webapp_one_name}.azurewebsites.net"
  }

  tags = {
    environment = var.environment
    owner       = var.owner
  }
}
