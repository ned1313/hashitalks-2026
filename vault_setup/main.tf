provider "vault" {
  address = "http://localhost:8200"
  token   = "root"
}

resource "vault_mount" "kvv2" {
  path        = var.secret_mount_path
  type        = "kv"
  options     = { version = "2" }
  description = "KV Version 2 secret engine mount"

  depends_on = [docker_container.vault]
}

# Create a KV v2 secret backend
resource "vault_kv_secret_backend_v2" "main" {
  mount        = vault_mount.kvv2.path
  cas_required = false
  max_versions = 10
}

# Create a secret with burrito recipe
resource "vault_kv_secret_v2" "burrito_recipe" {
  mount     = vault_kv_secret_backend_v2.main.mount
  name      = var.secret_name
  data_json = jsonencode(var.burrito_recipe)
}

provider "azurerm" {
  features {
  }
}

data "azurerm_client_config" "current" {}

provider "azuread" {}

data "azuread_client_config" "current" {}

data "azuread_application_published_app_ids" "well_known" {}

resource "azuread_service_principal" "msgraph" {
  client_id    = data.azuread_application_published_app_ids.well_known.result.MicrosoftGraph
  use_existing = true
}

# Create an Azure AD application for the Vault Azure secrets engine
resource "azuread_application" "vault" {
  display_name = "vault-azure-secrets-engine"
  owners       = [data.azuread_client_config.current.object_id]

  required_resource_access {
    resource_app_id = data.azuread_application_published_app_ids.well_known.result.MicrosoftGraph

    resource_access {
      id   = azuread_service_principal.msgraph.app_role_ids["Application.ReadWrite.All"]
      type = "Role"
    }
  }

  password {
    display_name = "vault-managed"
  }
}

# Create a service principal for the Vault application
resource "azuread_service_principal" "vault" {
  client_id = azuread_application.vault.client_id
  owners    = [data.azuread_client_config.current.object_id]
}

# Grant contributor role to the Vault service principal at the subscription level
resource "azurerm_role_assignment" "vault_contributor" {
  scope                = "/subscriptions/${data.azurerm_client_config.current.subscription_id}"
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.vault.object_id
}

# Grant admin consent for Application.ReadWrite.All
resource "azuread_app_role_assignment" "vault_application_readwrite" {
  app_role_id         = azuread_service_principal.msgraph.app_role_ids["Application.ReadWrite.All"]
  principal_object_id = azuread_service_principal.vault.object_id
  resource_object_id  = azuread_service_principal.msgraph.object_id
}

# Set up the Azure secret engine
resource "vault_azure_secret_backend" "azure" {
  path                     = "azure"
  subscription_id          = data.azurerm_client_config.current.subscription_id
  tenant_id                = data.azurerm_client_config.current.tenant_id
  client_id                = azuread_application.vault.client_id
  client_secret_wo         = tolist(azuread_application.vault.password).0.value
  client_secret_wo_version = 1

  depends_on = [docker_container.vault, azuread_app_role_assignment.vault_application_readwrite]
}

# Pre-create an application for Vault dynamic credentials to avoid
# Azure AD eventual consistency errors when creating service principals.
resource "azuread_application" "vault_dynamic" {
  display_name = "vault-dynamic-credentials"
  owners       = [data.azuread_client_config.current.object_id]
}

resource "azuread_service_principal" "vault_dynamic" {
  client_id = azuread_application.vault_dynamic.client_id
  owners    = [data.azuread_client_config.current.object_id]
}

# Grant contributor role to the Vault dynamic credentials service principal at the subscription level
resource "azurerm_role_assignment" "vault_dynamic_contributor" {
  scope                = "/subscriptions/${data.azurerm_client_config.current.subscription_id}"
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.vault_dynamic.object_id
}

resource "vault_azure_secret_backend_role" "contributor" {
  backend = vault_azure_secret_backend.azure.path
  role    = "contributor"
  ttl     = 300
  max_ttl = 600

  application_object_id = azuread_application.vault_dynamic.object_id

  depends_on = [azuread_app_role_assignment.vault_application_readwrite]
}