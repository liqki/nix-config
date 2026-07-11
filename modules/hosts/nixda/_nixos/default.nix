{ lib, pkgs, ... }:

{
  imports = [ ./hardware.nix ];

  boot.kernelPackages = pkgs.linuxPackages_latest;
  hardware.enableRedistributableFirmware = lib.mkDefault true;
  boot.kernelModules = [ "synaptics_usb" ];

  system.stateVersion = "26.05";
}
