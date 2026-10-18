{
  # qemu guest agent for better integration with the proxmox host
  services.qemuGuest.enable = true;

  proxmox.qemuConf = {
    name = "nixling";

    cpu = "host";
    cores = 2;
    memory = 8192;
    bootSize = "512M";
    virtio0 = "local-zfs:vm-111-disk-0,discard=on,iothread=1,size=32G,ssd=1";

    bios = "ovmf";
  };
}
