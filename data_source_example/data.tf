#data "vault_kv_secret_v2" "example" {
#  name  = var.secret_name
#  mount = var.secret_mount_path
#}
#
## Create a key vault secret with the retrieved Vault secret value
#resource "azurerm_key_vault_secret" "example" {
#  name         = var.secret_name
#  value        = data.vault_kv_secret_v2.example.data_json
#  key_vault_id = azurerm_key_vault.example.id
#}