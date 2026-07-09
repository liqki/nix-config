{ lib, ... }:

{
  hardware.enableRedistributableFirmware = lib.mkDefault true;
  boot.kernelModules = [ "synaptics_usb" ];

  services.fprintd.enable = true;
}
