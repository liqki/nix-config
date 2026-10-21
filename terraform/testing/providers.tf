provider "proxmox" {
  endpoint  = var.pve_testing_endpoint
  api_token = var.pve_testing_api_token
  insecure  = true
  ssh {
    agent = true
  }
}

provider "pocketid" {
  base_url  = var.pocketid_testing_base_url
  api_token = var.pocketid_testing_api_token
}
