resource "proxmox_virtual_environment_container" "nixling" {
  node_name    = "pve-testing"
  vm_id        = 999
  unprivileged = true

  initialization {
    hostname = "nixling"

    ip_config {
      ipv4 {
        address = "192.168.178.246/24"
        gateway = "192.168.178.1"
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

  # TODO: bindmounts currently not working as needed, see https://github.com/bpg/terraform-provider-proxmox/issues/3028
  # instead use the following (temporarily comment out the mount_point block):

  # pct set 999 -mp0 /srv/immich,mp=/mnt/immich
  mount_point {
    volume = "/srv/immich"
    path   = "/mnt/immich"
  }

  # pct set 999 -mp1 /srv/opencloud,mp=/mnt/opencloud
  mount_point {
    volume = "/srv/opencloud"
    path   = "/mnt/opencloud"
  }

  # needs root@pam auth, so set manually via the gui
  device_passthrough {
    path = "/dev/dri/renderD128"
    gid  = 303
    mode = "0660"
  }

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
