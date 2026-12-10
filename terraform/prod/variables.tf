# Terraform variables are managed via sops-nix and imported as env vars with TF_VAR_ prefix.
variable "pve_prod_endpoint" {
  description = "Endpoint URL of the PVE instance"
  type        = string
}

variable "pve_prod_api_token" {
  description = "API token for the PVE instance"
  type        = string
  sensitive   = true
}

variable "pocketid_prod_base_url" {
  description = "Base URL of the PocketID service"
  type        = string
}

variable "pocketid_prod_api_token" {
  description = "API token for the PocketID service"
  type        = string
  sensitive   = true
}

variable "internal_url" {
  description = "Base URL for internal use"
  type        = string
}

variable "clix_url" {
  description = "Base URL for host clix"
  type        = string
}

variable "external_url" {
  description = "Base URL for external use"
  type        = string
}
