provider "vault" {
  address = var.vault_address
  token   = var.vault_token
}

# Retrieve dynamic Azure credentials from Vault's Azure secrets engine.
# These credentials are ephemeral and never stored in Terraform state.
ephemeral "vault_azure_access_credentials" "creds" {
  backend                     = "azure"
  role                        = "contributor"
  validate_creds              = true
  max_cred_validation_seconds = 60
}

provider "azurerm" {
  features {}

  client_id       = ephemeral.vault_azure_access_credentials.creds.client_id
  client_secret   = ephemeral.vault_azure_access_credentials.creds.client_secret
  subscription_id = var.subscription_id
  tenant_id       = var.tenant_id
}

resource "random_integer" "example" {
  min = 10000
  max = 99999
}

resource "azurerm_resource_group" "example" {
  name     = "ephemeral-creds-${random_integer.example.result}"
  location = var.location
}
