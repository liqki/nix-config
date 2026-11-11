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

      tailscale

      borg
      caddy
      immich
      jellyfin
      opencloud
      pocket-id
    ])
    ++ [
      (
        {
          config,
          ...
        }:
        {
          sops.secrets = {
            "tailscale/auth_key" = {
              owner = "root";
              group = "root";
            };
          };

          homelab.services.borg.timer = [ ];

          misc.services.tailscale.authKeyFile = config.sops.secrets."tailscale/auth_key".path;

          homelab.services.caddy.domain = domain;

          homelab.services.immich = {
            mediaDir = "/mnt/immich";
            uid = 1201;
          };

          homelab.services.opencloud = {
            mediaDir = "/mnt/opencloud";
            uid = 1202;
          };

          homelab.services.jellyfin = {
            mediaDir = "/mnt/jellyfin";
            uid = 1203;
          };
        }
      )
    ];
  };
}
