/*
ephemeral "vault_kv_secret_v2" "example" {
  name  = var.secret_name
  mount = var.secret_mount_path
}

# Create a Key Vault secret with the retrieved Vault secret value
resource "azurerm_key_vault_secret" "example" {
  name             = var.secret_name
  value_wo         = ephemeral.vault_kv_secret_v2.example.data_json
  value_wo_version = 1
  key_vault_id     = azurerm_key_vault.example.id
}
*/