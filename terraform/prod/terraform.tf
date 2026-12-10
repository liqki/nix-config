terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = ">= 0.106.0"
    }

    pocketid = {
      source  = "trozz/pocketid"
      version = ">= 2.4.2"
    }
  }
}
