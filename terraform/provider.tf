terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "3.105.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "tfstate-rg"             # Назва РГ для зберігання стану
    storage_account_name = "tfstatesmachno"         # Унікальна назва вашого Storage Account
    container_name       = "tfstate"                # Назва контейнера всередині
    key                  = "terraform.tfstate" # Назва самого файлу стану
  }
}
provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
  subscription_id = var.subscription_id
}
