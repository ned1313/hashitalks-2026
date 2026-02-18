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
  ephemeral   = true
}

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "tenant_id" {
  description = "Azure AD tenant ID"
  type        = string
}

variable "location" {
  description = "Azure region for the resource group"
  type        = string
  default     = "East US"
}
