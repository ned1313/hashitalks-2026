variable "burrito_recipe" {
  description = "Secret information for the burrito recipe"
  type = object({
    ingredients  = string
    instructions = string
    chef_notes   = optional(string, "")
  })

  sensitive = true
}

variable "secret_mount_path" {
  description = "Mount path for the Vault KV v2 secret engine"
  type        = string
  default     = "secret"
}

variable "secret_name" {
  description = "Name of the secret to create"
  type        = string
}