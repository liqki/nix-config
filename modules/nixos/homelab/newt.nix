{
  flake.modules.nixos.newt =
    {
      config,
      lib,
      pkgs,
      private,
      ...
    }:

    let
      newt = pkgs.fosrl-newt.overrideAttrs (
        finalAttrs: _: {
          version = "1.22.2";
          src = pkgs.fetchFromGitHub {
            owner = "fosrl";
            repo = "newt";
            tag = finalAttrs.version;
            hash = "sha256-en7o/VKg5HTfzWs+lz+P+ahaugmzSxyi/NuBqsHj534=";
          };
          vendorHash = "sha256-6102OzGYL3esWPLTwh5ZRpJuskFxeeXqVxa1hLL7+oU=";
        }
      );

      geoblockingRules = [
        {
          action = "pass";
          match = "country";
          value = "DE";
          priority = 1;
          enabled = true;
        }
        {
          action = "pass";
          match = "country";
          value = "AT";
          priority = 2;
          enabled = true;
        }
        {
          action = "deny";
          match = "country";
          value = "ALL";
          priority = 3;
          enabled = true;
        }
      ];
    in
    {
      config = {
        sops.secrets = {
          "newt/credentials" = { };
        };

        services.newt = {
          enable = true;
          package = newt;

          # format:
          # credentials = |
          #   NEWT_ID=<newt_id>
          #   NEWT_SECRET=<newt_secret>
          environmentFile = config.sops.secrets."newt/credentials".path;

          settings.endpoint = "https://pangolin.${private.external_domain}";

          blueprint = {
            public-policies = {
              geoblocking-default = {
                name = "Geoblocking Default";
                sso = false;
                apply-rules = true;
                rules = geoblockingRules;
              };

              mtls = {
                name = "mTLS";
                sso = false;
                mtls = {
                  enabled = true;
                  ca-certificates = [
                    private.mtls_public_cert
                  ];
                };
              };
            };

            public-resources = {
              pocket-id = {
                name = "Pocket ID";
                full-domain = "${config.homelab.services.pocket-id.domain}";
                mode = "http";
                enabled = true;
                ssl = true;
                policy = "geoblocking-default";
                targets = [
                  {
                    site = "clix";
                    method = "http";
                    hostname = "127.0.0.1";
                    port = config.services.pocket-id.settings.PORT;
                    enabled = true;
                  }
                ];
              };

              opencloud = {
                name = "OpenCloud";
                full-domain = "cloud.${private.external_domain}";
                tls-server-name = "cloud.${private.external_domain}";
                mode = "http";
                enabled = true;
                ssl = true;
                policy = "mtls";
                targets = [
                  {
                    site = "clix";
                    method = "https";
                    hostname = "127.0.0.1";
                    # proxy to local caddy reverse proxy
                    port = 443;
                    enabled = true;
                  }
                ];
              };

              immich = {
                name = "Immich";
                full-domain = "immich.${private.external_domain}";
                mode = "http";
                enabled = true;
                ssl = true;
                policy = "mtls";
                targets = [
                  {
                    site = "clix";
                    method = "http";
                    hostname = config.services.immich.host;
                    port = config.services.immich.port;
                    enabled = true;
                  }
                ];
              };
            };
          };
        };
      };
    };
}
