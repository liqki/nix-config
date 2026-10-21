# Terraform variables are managed via sops-nix and imported as env vars with TF_VAR_ prefix.
variable "pve_testing_endpoint" {
  description = "Endpoint URL of the PVE instance"
  type        = string
}

variable "pve_testing_api_token" {
  description = "API token for the PVE instance"
  type        = string
  sensitive   = true
}

variable "pocketid_testing_base_url" {
  description = "Base URL of the PocketID service"
  type        = string
}

variable "pocketid_testing_api_token" {
  description = "API token for the PocketID service"
  type        = string
  sensitive   = true
}

variable "immich_testing_url" {
  description = "URL of the Immich service"
  type        = string
}

variable "opencloud_testing_url" {
  description = "URL of the OpenCloud service"
  type        = string
}
