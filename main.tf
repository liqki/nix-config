locals {
  gateway = "192.168.178.1"
}

resource "proxmox_virtual_environment_container" "nixling" {
  provider = proxmox.pve-testing

  node_name    = "pve-testing"
  vm_id        = 999
  unprivileged = true

  initialization {
    hostname = "nixling"

    ip_config {
      ipv4 {
        address = "192.168.178.246/24"
        gateway = local.gateway
      }
    }
  }

  cpu {
    cores = 2
  }

  memory {
    dedicated = 4096
    swap      = 1024
  }

  disk {
    datastore_id = "local-zfs"
    size         = 20
  }

  # mount_point {

  # }

  features {
    nesting = true
  }

  network_interface {
    name = "eth0"
  }

  operating_system {
    template_file_id = "local:vztmpl/nixling.tar.xz"
    type             = "nixos"
  }
}
