terraform {
  backend "azurerm" {
    resource_group_name  = "rg1512"
    storage_account_name = "tfbackend1512"
    container_name       = "tfbackend"
    key                  = "containerapps-dev.tfstate"
    #use_azuread_auth     = true
  }
}