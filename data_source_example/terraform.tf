terraform {
  required_providers {
    vault = {
      source  = "hashicorp/vault"
      version = "~>5.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>4.0"
    }
  }
}