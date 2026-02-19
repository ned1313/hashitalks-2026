# Data Source Example

This Terraform configuration demonstrates two problems with secrets in Terraform and their solutions using ephemeral values and write-only arguments.

## Problem 1: Secrets in State from Data Source

**The problem (`data.tf`)** — Uses the `vault_kv_secret_v2` **data source** to read a secret from Vault and the standard `value` argument on `azurerm_key_vault_secret` to store it in Azure Key Vault. Both the data source and the resource persist the secret value in Terraform state in plain text — and in any saved plan files.

**The solution (`ephemeral.tf`)** — Contains commented-out code that replaces `data.tf` with:

- The `vault_kv_secret_v2` **ephemeral resource** — retrieves the secret without writing it to state.
- The `value_wo` **write-only argument** on `azurerm_key_vault_secret` — sends the secret to Azure without recording it in state.

Together, these keep the secret value out of Terraform state and plan files entirely.

### Switching to the Ephemeral Approach

1. Comment out or delete the contents of `data.tf`
2. Uncomment the code block in `ephemeral.tf`
3. Run `terraform plan` and `terraform apply`

## Problem 2: Variable Secrets in Plan File

**The problem (`variables.tf`)** — The Vault token is passed as a sensitive input variable. While `sensitive = true` redacts the value from CLI output, the token is still included in a saved plan file.

**The solution (`variables.tf`)** — Adding `ephemeral = true` to the `vault_token` variable keeps its value out of the plan file entirely.

### Applying the Fix

Add `ephemeral = true` to the `vault_token` variable block in `variables.tf`.

## Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.11.0
- A running Vault server with a KV v2 secrets engine (see [`vault_setup`](../vault_setup/))
- An Azure subscription with permissions to create resource groups, Key Vaults, and Key Vault secrets
- Azure CLI authenticated (`az login`)

## Usage

```bash
terraform init
terraform plan -out tfplan
terraform apply tfplan
```

## Files

| File | Description |
|------|-------------|
| `terraform.tf` | Provider version constraints. |
| `main.tf` | Provider configuration, Azure resource group, and Key Vault. |
| `data.tf` | Data source approach — reads the Vault secret and writes it to Key Vault (secret stored in state). |
| `ephemeral.tf` | Ephemeral approach (commented out) — reads the Vault secret ephemerally and writes it with a write-only argument (secret **not** stored in state). |
| `variables.tf` | Input variable definitions. |
| `terraform.tfvars` | Default variable values for the demo. |

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~>4.0 |
| <a name="requirement_vault"></a> [vault](#requirement\_vault) | ~>5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 4.60.0 |
| <a name="provider_random"></a> [random](#provider\_random) | 3.8.1 |
| <a name="provider_vault"></a> [vault](#provider\_vault) | 5.7.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [azurerm_key_vault.example](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault) | resource |
| [azurerm_key_vault_secret.example](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault_secret) | resource |
| [azurerm_resource_group.example](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [random_integer.example](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/integer) | resource |
| [azurerm_client_config.example](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) | data source |
| [vault_kv_secret_v2.example](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/data-sources/kv_secret_v2) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_secret_mount_path"></a> [secret\_mount\_path](#input\_secret\_mount\_path) | Mount path for the Vault KV v2 secret engine | `string` | n/a | yes |
| <a name="input_secret_name"></a> [secret\_name](#input\_secret\_name) | Name of the secret in Vault | `string` | n/a | yes |
| <a name="input_vault_address"></a> [vault\_address](#input\_vault\_address) | Address of the Vault server | `string` | `"http://localhost:8200"` | no |
| <a name="input_vault_token"></a> [vault\_token](#input\_vault\_token) | Token for authenticating with Vault | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->
