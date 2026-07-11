{
  flake.modules.nixos.bootloader =
    { lib, ... }:
    {
      boot.loader = {
        systemd-boot = {
          enable = true;
        };

        efi.canTouchEfiVariables = true;
      };
    };
}
