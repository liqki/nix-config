{ config, inputs, ... }:

{
  flake.modules.nixos.core.imports = with config.flake.modules.nixos; [
    inputs.disko.nixosModules.disko

    bootloader
    home-manager
    misc
    nix
    packages
    security
    shell
    sops
    users
  ];
}
