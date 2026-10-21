{ config, inputs, ... }:

let
  private = inputs.nix-private.lib.private;
  domain = private.testing_domain;
in
{
  nixosHosts.nixling = {
    primaryUser = "leon";
    fullName = "Leon";
    hashedPassword = private.hosts.nixling.password;
    system = "x86_64-linux";

    sshKeys = [
      private.internal_key
    ];

    modules = [
      "${inputs.nixpkgs}/nixos/modules/virtualisation/proxmox-lxc.nix"

      ./_nixos
    ]
    ++ (with config.flake.modules.nixos; [
      server

      caddy
      immich
      pocket-id
    ])
    ++ [
      {
        homelab.services.caddy.domain = domain;

        homelab.services.immich = {
          mediaDir = "/mnt/immich";
          uid = 1201;
        };
      }
    ];
  };
}
