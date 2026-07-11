{ config, ... }:

{
  flake.modules.nixos.core.imports = with config.flake.modules.nixos; [
    bootloader
    home-manager
    misc
    nix
    packages
    security
    shell
    users
  ];
}
