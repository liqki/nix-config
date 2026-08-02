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
      ./_nixos
    ]
    ++ (with config.flake.modules.nixos; [
      server

      caddy
    ])
    ++ [
      {
        homelab.services.caddy.domain = domain;

        # reverse proxy for proxmox host
        services.caddy.virtualHosts."${domain}" = {
          useACMEHost = domain;
          extraConfig = ''
            reverse_proxy https://192.168.178.254:8006 {
              transport http {
                tls_insecure_skip_verify
              }
            }
          '';
        };
      }
    ];

  };
}
