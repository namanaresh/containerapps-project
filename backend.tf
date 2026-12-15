terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "tfbackend1512"
    container_name       = "tfbacked"
    key                  = "containerapps-dev.tfstate"
    use_azuread_auth     = true
  }
}