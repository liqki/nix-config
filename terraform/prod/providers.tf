# use pam auth to allow bind mounts and device passthroughs
# required env vars:
# PROXMOX_VE_USERNAME
# PROXMOX_VE_PASSWORD
provider "proxmox" {
  endpoint = var.pve_prod_endpoint
  # api_token = var.pve_prod_api_token
  insecure = true
  ssh {
    agent = true
  }
}

provider "pocketid" {
  base_url  = var.pocketid_prod_base_url
  api_token = var.pocketid_prod_api_token
}
