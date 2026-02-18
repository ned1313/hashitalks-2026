# Vault Setup

This Terraform configuration provisions a local HashiCorp Vault development server in Docker and configures it with:

- A **KV v2 secrets engine** for storing static secrets (e.g., a burrito recipe).
- An **Azure secrets engine** backed by a dedicated Azure AD service principal, capable of generating dynamic Azure credentials with Contributor access.

## Architecture

The module performs the following steps:

1. **Vault Dev Server** — Runs a Vault 1.20 container in Docker with a dev root token, exposed on `localhost:8200`.
2. **KV v2 Secret Engine** — Mounts a KV v2 engine and stores a secret from the `burrito_recipe` variable.
3. **Azure AD Application & Service Principal** — Creates an Azure AD application (`vault-azure-secrets-engine`) with `Application.ReadWrite.All` permissions on Microsoft Graph so Vault can manage applications and service principals.
4. **Azure Secrets Engine** — Configures the Vault Azure secrets engine using the service principal's credentials (passed via a [write-only attribute](https://developer.hashicorp.com/terraform/language/values/variables#ephemeral-variables-write-only-attributes) so the secret is never stored in state).
5. **Dynamic Credentials Role** — Defines a `contributor` role that generates short-lived Azure credentials (TTL 5 min / max 10 min) with Contributor access at the subscription scope. A pre-created application (`vault-dynamic-credentials`) is used to avoid Azure AD eventual consistency errors.

## Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.11.0
- [Docker](https://www.docker.com/get-started) running locally
- An Azure subscription with permissions to:
  - Create Azure AD applications and service principals
  - Assign RBAC roles at the subscription level
  - Grant admin consent for Microsoft Graph API permissions
- Azure CLI authenticated (`az login`) or equivalent credentials configured for the AzureRM and AzureAD providers

## Usage

```bash
terraform init
terraform apply
```

Once applied, Vault is available at `http://localhost:8200` (token: `root`). You can generate dynamic Azure credentials with:

```bash
export VAULT_ADDR=http://localhost:8200
export VAULT_TOKEN=root
vault read azure/creds/contributor
```

## Files

| File | Description |
|------|-------------|
| `terraform.tf` | Provider version constraints and required Terraform version. |
| `main.tf` | Core configuration: Vault secrets engines, Azure AD resources, and the Azure secrets backend + role. |
| `main.vault.tf` | Docker image and container resources for the Vault dev server. |
| `variables.tf` | Input variable definitions. |
| `outputs.tf` | Output definitions (currently empty). |
| `terraform.tfvars` | Default variable values for the demo. |

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11.0 |
| <a name="requirement_azuread"></a> [azuread](#requirement\_azuread) | ~> 3.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.0 |
| <a name="requirement_docker"></a> [docker](#requirement\_docker) | ~> 3.0 |
| <a name="requirement_vault"></a> [vault](#requirement\_vault) | ~> 5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azuread"></a> [azuread](#provider\_azuread) | 3.7.0 |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 4.60.0 |
| <a name="provider_docker"></a> [docker](#provider\_docker) | 3.6.2 |
| <a name="provider_vault"></a> [vault](#provider\_vault) | 5.7.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [azuread_app_role_assignment.vault_application_readwrite](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/app_role_assignment) | resource |
| [azuread_application.vault](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/application) | resource |
| [azuread_application.vault_dynamic](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/application) | resource |
| [azuread_service_principal.msgraph](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/service_principal) | resource |
| [azuread_service_principal.vault](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/service_principal) | resource |
| [azuread_service_principal.vault_dynamic](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/resources/service_principal) | resource |
| [azurerm_role_assignment.vault_contributor](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_role_assignment.vault_dynamic_contributor](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [docker_container.vault](https://registry.terraform.io/providers/kreuzwerker/docker/latest/docs/resources/container) | resource |
| [docker_image.vault](https://registry.terraform.io/providers/kreuzwerker/docker/latest/docs/resources/image) | resource |
| [vault_azure_secret_backend.azure](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/azure_secret_backend) | resource |
| [vault_azure_secret_backend_role.contributor](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/azure_secret_backend_role) | resource |
| [vault_kv_secret_backend_v2.main](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/kv_secret_backend_v2) | resource |
| [vault_kv_secret_v2.burrito_recipe](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/kv_secret_v2) | resource |
| [vault_mount.kvv2](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/mount) | resource |
| [azuread_application_published_app_ids.well_known](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/data-sources/application_published_app_ids) | data source |
| [azuread_client_config.current](https://registry.terraform.io/providers/hashicorp/azuread/latest/docs/data-sources/client_config) | data source |
| [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_burrito_recipe"></a> [burrito\_recipe](#input\_burrito\_recipe) | Secret information for the burrito recipe | <pre>object({<br/>    ingredients  = string<br/>    instructions = string<br/>    chef_notes   = optional(string, "")<br/>  })</pre> | n/a | yes |
| <a name="input_secret_mount_path"></a> [secret\_mount\_path](#input\_secret\_mount\_path) | Mount path for the Vault KV v2 secret engine | `string` | `"secret"` | no |
| <a name="input_secret_name"></a> [secret\_name](#input\_secret\_name) | Name of the secret to create | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->
