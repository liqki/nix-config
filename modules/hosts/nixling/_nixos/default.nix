{ lib, ... }:

{
  imports = [
    ./reverse-proxy.nix
  ];

  boot.loader.systemd-boot.enable = lib.mkForce false;

  proxmoxLXC.manageHostName = true;

  # wpa_supplicant breaks rebuilding on lxc containers
  networking.wireless.enable = lib.mkForce false;

  security.sudo.wheelNeedsPassword = false;

  system.stateVersion = "26.05";
}
