{ config, ... }:
{
  flake.modules.nixos.desktop.imports = with config.flake.modules.nixos; [
    bluetooth
    sddm
    sound
  ];
}
