{
  flake.modules.nixos.caddy =
    {
      config,
      lib,
      primaryUser,
      private,
      ...
    }:

    let
      service = "caddy";
      cfg = config.homelab.services.${service};
    in
    {
      options.homelab.services.${service} = {
        domain = lib.mkOption {
          type = lib.types.str;
          default = private.internal_domain;
        };
      };

      config = {
        sops.secrets = {
          "cloudflare_api_token" = {
            owner = config.services.caddy.user;
            group = config.services.caddy.group;
          };
        };

        networking.firewall.allowedTCPPorts = [
          80
          443
        ];

        security.acme = {
          acceptTerms = true;
          defaults.email = private.users.${primaryUser}.email;

          certs.${cfg.domain} = {
            reloadServices = [ "caddy.service" ];
            domain = cfg.domain;
            extraDomainNames = [ "*.${cfg.domain}" ];

            dnsProvider = "cloudflare";
            dnsResolver = "1.1.1.1:53";
            dnsAuthoritativePropagationCheck = true;
            dnsRecursivePropagationCheck = true;

            group = config.services.caddy.group;
            environmentFile = config.sops.secrets.cloudflare_api_token.path;
          };
        };

        services.caddy = {
          enable = true;

          globalConfig = ''
            auto_https off
          '';

          virtualHosts = {
            "http://${cfg.domain}".extraConfig = ''
              redir https://{host}{uri}
            '';

            "http://*.${cfg.domain}".extraConfig = ''
              redir https://{host}{uri}
            '';
          };
        };
      };
    };
}
