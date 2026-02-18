variable "secret_mount_path" {
  description = "Mount path for the Vault KV v2 secret engine"
  type        = string
}

variable "secret_name" {
  description = "Name of the secret in Vault"
  type        = string
}

variable "vault_address" {
  description = "Address of the Vault server"
  type        = string
  default     = "http://localhost:8200"
}

variable "vault_token" {
  description = "Token for authenticating with Vault"
  type        = string
  default     = "root"
  sensitive   = true

}