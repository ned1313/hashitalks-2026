# Vault Setup

This Terraform configuration provisions a local HashiCorp Vault development server in Docker and configures it with a **KV v2 secrets engine** for storing static secrets (e.g., a burrito recipe).

## Architecture

1. **Vault Dev Server** — Runs a Vault 1.20 container in Docker with a dev root token, exposed on `localhost:8200`.
2. **KV v2 Secret Engine** — Mounts a KV v2 engine and stores a secret from the `burrito_recipe` variable.

## Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.11.0
- [Docker](https://www.docker.com/get-started) running locally

## Usage

```bash
terraform init
terraform apply
```

Once applied, Vault is available at `http://localhost:8200` (token: `root`). You can read the stored secret with:

```bash
export VAULT_ADDR=http://localhost:8200
export VAULT_TOKEN=root
vault kv get burrito_secrets/burrito-recipe
```

## Files

| File | Description |
|------|-------------|
| `terraform.tf` | Provider version constraints and required Terraform version. |
| `main.tf` | Vault provider configuration, KV v2 engine mount, and secret creation. |
| `main.vault.tf` | Docker image and container resources for the Vault dev server. |
| `variables.tf` | Input variable definitions. |
| `outputs.tf` | Output definitions (currently empty). |
| `terraform.tfvars` | Default variable values for the demo. |

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11.0 |
| <a name="requirement_docker"></a> [docker](#requirement\_docker) | ~> 3.0 |
| <a name="requirement_vault"></a> [vault](#requirement\_vault) | ~> 5.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_docker"></a> [docker](#provider\_docker) | 3.6.2 |
| <a name="provider_vault"></a> [vault](#provider\_vault) | 5.7.0 |

## Modules

No modules.

## Resources

| Name | Type |
|------|------|
| [docker_container.vault](https://registry.terraform.io/providers/kreuzwerker/docker/latest/docs/resources/container) | resource |
| [docker_image.vault](https://registry.terraform.io/providers/kreuzwerker/docker/latest/docs/resources/image) | resource |
| [vault_kv_secret_backend_v2.main](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/kv_secret_backend_v2) | resource |
| [vault_kv_secret_v2.burrito_recipe](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/kv_secret_v2) | resource |
| [vault_mount.kvv2](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/mount) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_burrito_recipe"></a> [burrito\_recipe](#input\_burrito\_recipe) | Secret information for the burrito recipe | <pre>object({<br/>    ingredients  = string<br/>    instructions = string<br/>    chef_notes   = optional(string, "")<br/>  })</pre> | n/a | yes |
| <a name="input_secret_mount_path"></a> [secret\_mount\_path](#input\_secret\_mount\_path) | Mount path for the Vault KV v2 secret engine | `string` | `"secret"` | no |
| <a name="input_secret_name"></a> [secret\_name](#input\_secret\_name) | Name of the secret to create | `string` | n/a | yes |

## Outputs

No outputs.
<!-- END_TF_DOCS -->
