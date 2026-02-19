# Get Those Secrets Out Of State! - HashiTalks 2026

This is the repository for my HashiTalks 2026 presentation. There are two Terraform configurations used to show how ephemeral values and write-only arguments help to protect secret values.

## General Prerequisites

- [Terraform](https://www.terraform.io/downloads) >= 1.11.0
- [Docker Desktop](https://www.docker.com/get-started) running locally
- An Azure subscription with permissions to create resource groups, Key Vaults, and manage Key Vault secrets
- Azure CLI authenticated (`az login`)

## Vault Setup

The `vault_setup` directory has a Terraform configuration that stands up a Vault dev server using your local Docker Desktop. On the Vault server it sets up the following:

- A KV v2 secrets engine mounted at `burrito_secrets`
- A secret called `burrito-recipe` containing a sample recipe

After applying, Vault is available at `http://localhost:8200` (token: `root`).

See the [vault_setup README](vault_setup/README.md) for full details.

## Data Source Example

The `data_source_example` directory demonstrates two problems and their solutions:

### Problem 1: Secrets in State from Data Source

**The problem (`data.tf`)** — Uses the `vault_kv_secret_v2` **data source** to retrieve the burrito recipe from Vault and writes it to an Azure Key Vault secret using the standard `value` argument. Both the data source and the resource store the secret value in Terraform state in plain text.

**The solution (`ephemeral.tf`)** — Contains commented-out code that replaces `data.tf` using the `vault_kv_secret_v2` **ephemeral resource** and the `value_wo` **write-only argument** on the Key Vault secret. This keeps the secret value out of state entirely.

To switch from the data source approach to the ephemeral approach during the demo, comment out `data.tf` and uncomment the blocks in `ephemeral.tf`.

### Problem 2: Variable Secrets in Plan File

**The problem (`variables.tf`)** - The Vault token is being passed using an input variable. The token will be included in a saved plan file.

**The solution (`variables.tf`)** - Setting the `vault_token` to be ephemeral keeps its value out of the plan file.

To update the configuration, add the line `ephemeral = true` to the `vault_token` input variable.

See the [data_source_example README](data_source_example/README.md) for full details.
