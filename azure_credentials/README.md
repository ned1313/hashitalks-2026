# Azure Credentials

This Terraform configuration demonstrates using Vault's [ephemeral resources](https://developer.hashicorp.com/terraform/language/resources/ephemeral) to obtain dynamic Azure credentials from the Azure secrets engine and use them to provision Azure infrastructure — without ever persisting secrets in Terraform state.

## Architecture

1. **Ephemeral Vault Credentials** — The `vault_azure_access_credentials` ephemeral resource requests dynamic service principal credentials from Vault's `azure/contributor` role. Credentials are validated before use and are never written to state.
2. **AzureRM Provider** — The `azurerm` provider is configured with the ephemeral `client_id` and `client_secret`, enabling Terraform to authenticate to Azure using short-lived, Vault-managed credentials.
3. **Resource Group** — Creates an Azure resource group as a proof-of-concept for infrastructure provisioned with dynamic credentials.

## Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.11
- A running Vault server with the Azure secrets engine configured and a `contributor` role (see the [`vault_setup`](../vault_setup/) configuration)
- An Azure subscription ID and tenant ID

## Usage

```bash
terraform init
terraform apply -var="subscription_id=<YOUR_SUBSCRIPTION_ID>" -var="tenant_id=<YOUR_TENANT_ID>"
```

Or create a `terraform.tfvars` file:

```hcl
subscription_id = "00000000-0000-0000-0000-000000000000"
tenant_id       = "00000000-0000-0000-0000-000000000000"
```

## Files

| File | Description |
|------|-------------|
| `terraform.tf` | Provider version constraints and required Terraform version. |
| `main.tf` | Ephemeral credential retrieval from Vault, AzureRM provider configuration, and resource group creation. |
| `variables.tf` | Input variable definitions. |

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~>4.0 |
| <a name="requirement_random"></a> [random](#requirement\_random) | ~>3.0 |
| <a name="requirement_vault"></a> [vault](#requirement\_vault) | ~>5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 4.60.0 |
| <a name="provider_random"></a> [random](#provider\_random) | 3.8.1 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [azurerm_resource_group.example](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [random_integer.example](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/integer) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_location"></a> [location](#input\_location) | Azure region for the resource group | `string` | `"East US"` | no |
| <a name="input_subscription_id"></a> [subscription\_id](#input\_subscription\_id) | Azure subscription ID | `string` | n/a | yes |
| <a name="input_tenant_id"></a> [tenant\_id](#input\_tenant\_id) | Azure AD tenant ID | `string` | n/a | yes |
| <a name="input_vault_address"></a> [vault\_address](#input\_vault\_address) | Address of the Vault server | `string` | `"http://localhost:8200"` | no |
| <a name="input_vault_token"></a> [vault\_token](#input\_vault\_token) | Token for authenticating with Vault | `string` | `"root"` | no |

## Outputs

No outputs.
<!-- END_TF_DOCS -->
