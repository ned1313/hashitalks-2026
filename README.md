# Get Those Secrets Out Of State! - HashiTalks 2026

This is the repository for my HashiTalks 2026 presentation. There are three Terraform configurations used to show how ephemeral values and write-only arguments help to protect secret values.

## General Prerequisites


## Vault Setup

The `vault_setup` directory has a Terraform configuration that stands up a Vault server using your local Docker Desktop. On the Vault server it sets up the following:

* A kvv2 backend with a secret called `burrito-recipe`
* An Azure secrets backend with a single role called `contributor`

To support the Azure secrets backend, the configuration also provisions two Azure service principals. The first has permissions to create and managed service principals. The second is used with the `contributor` role.

## Data Source Example

The `data_source_example` configuration starts out by using the Vault kvv2 secret data source to retrieve the burrito-recipe and then write it to an Azure Key Vault. The purpose is to show that the data source and resource both store the secret value in state. That's no bueno! The commented out blocks in the `ephemeral.tf` file can be used to replace the contents of the `data.tf` file. They use the ephemeral resource for Vault's kvv2 secrets and the write-only argument for a Key Vault secret. This will remove the secret value from being housed in state entirely.

## Azure Credentials

The `azure_credentials` configuration uses the Vault Azure backend to generate credentials dynamically and feed them to the Azure provider. The Vault token is also using a variable marked as ephemeral, so it won't be stored in state or in a plan file. 