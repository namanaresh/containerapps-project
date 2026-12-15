resource "azurerm_container_registry" "acr" {
  name                = var.registr_name
  resource_group_name = var.rg
  location            = var.location
  sku                 = "Basic"
  admin_enabled       = false
}
resource "azurerm_user_assigned_identity" "apps" {
  name                = "id-acr-dev"
  resource_group_name = var.rg
  location            = var.location
}
resource "azurerm_role_assignment" "acr_pull" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.apps.principal_id
}
resource "azurerm_log_analytics_workspace" "logs" {
  name                = "log-azcontainer"
  resource_group_name = var.rg
  location            = var.location
  sku                 = "PerGB2018"
  retention_in_days   = 30
}
resource "azurerm_container_app_environment" "env" {
  name                       = "az-container-workspace"
  resource_group_name        = var.rg
  location                   = var.location
  log_analytics_workspace_id = azurerm_log_analytics_workspace.logs.id
}
resource "azurerm_container_app" "backend" {
  name                         = "backend"
  resource_group_name          = var.rg
  container_app_environment_id = azurerm_container_app_environment.env.id
  revision_mode                = "Single"

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.apps.id]
  }

  registry {
    server   = azurerm_container_registry.acr.login_server
    identity = azurerm_user_assigned_identity.apps.id
  }

  template {
    min_replicas = 0
    max_replicas = 1
    container {
      name   = "backend"
      image  = "${azurerm_container_registry.acr.login_server}/backend:52"
      cpu    = 0.25
      memory = "0.5Gi"
    }
  }

  ingress {
    external_enabled = false
    target_port      = 8080
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }
}
resource "azurerm_container_app" "frontend" {
  name                         = "frontend"
  resource_group_name          = var.rg
  container_app_environment_id = azurerm_container_app_environment.env.id
  revision_mode                = "Single"

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.apps.id]
  }

  registry {
    server   = azurerm_container_registry.acr.login_server
    identity = azurerm_user_assigned_identity.apps.id
  }

  template {
    min_replicas = 0
    max_replicas = 1
    container {
      name   = "frontend"
      image  = "${azurerm_container_registry.acr.login_server}/frontend:52"
      cpu    = 0.25
      memory = "0.5Gi"
    }
  }

  ingress {
    external_enabled = false
    target_port      = 80
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }
}