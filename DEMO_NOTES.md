# Demo Actions

## Pre-talk

* Deploy the contents of the vault_setup directory
* Deploy the contents of the data_source_example (use a plan file!)
* Initialize the azure_credentials config
* Set the Vault environment variables:

  ```bash
  $env:VAULT_ADDR="http://localhost:8200"
  $env:VAULT_TOKEN="root"  
  ```

## First Demo

* Talk through the current setup
* Show the Vault UI (http://localhost:8200)
  * Show the secret backends and secret values
  * Show the azure role with CLI
* Talk through the data source example
* Show how the secret is stored in state
* Show how the secrets is stored in the plan file too

## Second Demo

* Comment out the data source code
* Uncomment the ephemeral code and explain it
* Run a Terraform plan with saved file
* Apply the plan and walk through the output
* Confirm the secret is no longer in state or plan
* Show how changing the version forces replacement

## Third Demo

* Walk through the Azure credentials config
* Deploy the config
* Show how the vault creds and azure creds are ephemeral
