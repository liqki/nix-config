resource "proxmox_virtual_environment_container" "clix" {
  node_name    = "pve"
  vm_id        = 111
  unprivileged = true

  initialization {
    hostname = "clix"

    ip_config {
      ipv4 {
        address = "192.168.178.210/24"
        gateway = "192.168.178.1"
      }
    }
  }

  cpu {
    cores = 4
  }

  memory {
    dedicated = 8192
    swap      = 1024
  }

  disk {
    datastore_id = "local-zfs"
    size         = 20
  }

  # zfs dataset creation for bindmounts:
  # zfs create -o mountpoint=/srv/immich nvme/services/immich
  # chown 101201:101201 /srv/immich

  # TODO: bindmounts currently not working as needed, see https://github.com/bpg/terraform-provider-proxmox/issues/3028
  # instead use the following (temporarily comment out the mount_point block):

  # pct set 111 -mp0 /srv/immich,mp=/mnt/immich
  mount_point {
    volume = "/srv/immich"
    path   = "/mnt/immich"
  }

  # pct set 111 -mp1 /srv/opencloud,mp=/mnt/opencloud
  mount_point {
    volume = "/srv/opencloud"
    path   = "/mnt/opencloud"
  }

  # pct set 111 -mp2 /srv/jellyfin,mp=/mnt/jellyfin
  mount_point {
    volume = "/srv/jellyfin"
    path   = "/mnt/jellyfin"
  }

  # needed for hardware acceleration
  device_passthrough {
    path = "/dev/dri/renderD128"
    gid  = 303
    mode = "0660"
  }

  # needed for tailscale
  device_passthrough {
    path = "/dev/net/tun"
  }

  features {
    nesting = true
  }

  network_interface {
    name = "eth0"
  }

  operating_system {
    template_file_id = "local:vztmpl/clix.tar.xz"
    type             = "nixos"
  }
}
