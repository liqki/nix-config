# Terraform variables are managed via sops-nix and imported as env vars with TF_VAR_ prefix.
terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.106.0"
    }
  }

  # Cloudflare R2 remote state backend
  # required env vars:
  # AWS_ACCESS_KEY_ID     - R2 token
  # AWS_SECRET_ACCESS_KEY - R2 secret
  # AWS_ENDPOINT_URL_S3   - R2 location
  backend "s3" {
    bucket       = "infra"
    key          = "nix-config/terraform.tfstate"
    region       = "auto"
    use_lockfile = true
    encrypt      = true

    # required for Cloudflare R2 compatibility
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true
  }
}

variable "pve_endpoint" {
  type = string
}

variable "pve_api_token" {
  type = string
}

variable "pve_testing_endpoint" {
  type = string
}

variable "pve_testing_api_token" {
  type = string
}

# provider "proxmox" {
#   alias     = "pve"
#   endpoint  = var.pve_endpoint
#   api_token = var.pve_api_token
#   insecure  = true
#   ssh {
#     agent = true
#   }
# }

provider "proxmox" {
  alias     = "pve-testing"
  endpoint  = var.pve_testing_endpoint
  api_token = var.pve_testing_api_token
  insecure  = true
  ssh {
    agent = true
  }
}
