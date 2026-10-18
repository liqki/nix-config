# inspired by https://github.com/IogaMaster/dotfiles/blob/main/main.tf
locals {
  # only hosts with a host.tf.json file are considered
  host_files = fileset(".", "modules/hosts/**/host.tf.json")
  all_hosts  = { for f in local.host_files : f => jsondecode(file(f)) }

  proxmox_hosts = {
    for f, content in local.all_hosts : f => content
    if lookup(content, "provider", "") == "proxmox"
  }

  other_hosts = {
    for f, content in local.all_hosts : f => content
    if lookup(content, "provider", "") != "proxmox"
  }
}

# use a debian cloud image to inject ssh keys and start the unattended nixos anywhere install
resource "proxmox_download_file" "debian_cloud" {
  for_each = local.proxmox_hosts

  node_name    = each.value.pve_node
  datastore_id = "local"
  content_type = "import"
  url          = "https://cloud.debian.org/images/cloud/bookworm/latest/debian-12-generic-amd64.qcow2"
  file_name    = "debian-12-generic-amd64.qcow2"
  # don't overwrite the file for different hosts if it already exists
  overwrite = false
}

# hardware mapping for the intel igpu for passthrough to the proxmox vms
resource "proxmox_hardware_mapping_pci" "intel_igpu" {
  name = "intel-igpu"

  map = [
    for host in local.proxmox_hosts : {
      node         = host.pve_node
      path         = host.igpu.path
      id           = host.igpu.id
      subsystem_id = host.igpu.subsystem_id
      iommu_group  = host.igpu.iommu_group
    }
    if try(host.igpu.enabled, false)
    && try(host.igpu.path, "") != ""
    && try(host.igpu.id, "") != ""
    && try(host.igpu.subsystem_id, "") != ""
    && try(host.igpu.iommu_group, "") != ""
  ]
}

# create proxmox vms for each proxmox host
resource "proxmox_virtual_environment_vm" "vm" {
  for_each = local.proxmox_hosts

  name      = each.value.hostname
  node_name = each.value.pve_node
  vm_id     = each.value.pve_vm_id

  cpu {
    cores = each.value.cpu_cores
    type  = "host"
  }

  memory {
    dedicated = each.value.memory
  }

  disk {
    datastore_id = "local-zfs"
    import_from  = proxmox_download_file.debian_cloud[each.key].id
    interface    = "virtio0"
    size         = each.value.disk_size
    discard      = "on"
  }

  network_device {
    bridge = "vmbr0"
  }

  serial_device {
    device = "socket"
  }

  agent {
    enabled = true
  }

  machine = "q35"
  bios    = "ovmf"
  efi_disk {
    datastore_id = "local-zfs"
  }

  dynamic "hostpci" {
    for_each = try(each.value.igpu.enabled, false) ? [1] : []

    content {
      device  = "hostpci0"
      mapping = proxmox_hardware_mapping_pci.intel_igpu.name
      pcie    = true
    }
  }

  initialization {
    datastore_id = "local-zfs"

    ip_config {
      ipv4 {
        address = each.value.pve_ipv4
        gateway = each.value.gateway
      }
    }

    user_account {
      username = "root"

      # temporary key for initial installation
      keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOQ6IUP3GOrAOebrD1vZv9iTrqR36okbcpYef2RI07pM"
      ]
    }
  }
}

# wait for the proxmox vms to be reachable via ssh before starting the nixos anywhere install
resource "terraform_data" "wait_for_proxmox_ssh" {
  for_each = local.proxmox_hosts

  depends_on = [
    proxmox_virtual_environment_vm.vm
  ]

  connection {
    type    = "ssh"
    host    = each.value.ipv4
    user    = "root"
    agent   = true
    timeout = "10m"
  }

  provisioner "remote-exec" {
    inline = [
      "cloud-init status --wait",
      "echo cloud-init finished"
    ]
  }
}

# deploy nixos anywhere on proxmox vms
module "deploy_proxmox" {
  for_each = local.proxmox_hosts
  depends_on = [
    terraform_data.wait_for_proxmox_ssh
  ]

  source                 = "github.com/nix-community/nixos-anywhere//terraform/all-in-one"
  target_host            = each.value.ipv4
  instance_id            = each.value.ipv4
  nixos_system_attr      = ".#nixosConfigurations.${each.value.hostname}.config.system.build.toplevel"
  nixos_partitioner_attr = ".#nixosConfigurations.${each.value.hostname}.config.system.build.diskoScript"
  nixos_facter_path      = "${trimsuffix(each.key, "host.tf.json")}_nixos/facter.json"
  install_user           = "root"
  target_user            = each.value.username
}

# deploy nixos anywhere on other hosts
module "deploy_other" {
  for_each = local.other_hosts

  source                 = "github.com/nix-community/nixos-anywhere//terraform/all-in-one"
  target_host            = each.value.ipv4
  instance_id            = each.value.ipv4
  nixos_system_attr      = ".#nixosConfigurations.${each.value.hostname}.config.system.build.toplevel"
  nixos_partitioner_attr = ".#nixosConfigurations.${each.value.hostname}.config.system.build.diskoScript"
  nixos_facter_path      = "${trimsuffix(each.key, "host.tf.json")}_nixos/facter.json"
  install_user           = "root"
  target_user            = each.value.username
}
