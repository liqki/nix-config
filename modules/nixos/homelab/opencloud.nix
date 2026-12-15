{
  flake.modules.nixos.opencloud =
    {
      config,
      lib,
      pkgs,
      pkgsUnstable,
      ...
    }:

    let
      service = "opencloud";
      cfg = config.homelab.services.${service};
      baseDomain = config.homelab.services.caddy.domain;
      idpUrl = "https://${config.homelab.services.pocket-id.domain}";
      sudo = "/run/wrappers/bin/sudo";
      systemctl = "${pkgs.systemd}/bin/systemctl";
      marker = "/tmp/opencloud-active";
    in
    {
      options.homelab.services.${service} = {
        mediaDir = lib.mkOption {
          type = lib.types.path;
          default = "/var/lib/opencloud";
        };

        subdomain = lib.mkOption {
          type = lib.types.str;
          default = "cloud";
        };

        overrideDomain = lib.mkOption {
          type = lib.types.str;
          default = null;
          description = "Override the default subdomain for this service. If set, 
            caddy will not create a virtual host for this service.";
        };

        domain = lib.mkOption {
          type = lib.types.str;
          readOnly = true;
          default =
            if cfg.overrideDomain != null then cfg.overrideDomain else "${cfg.subdomain}.${baseDomain}";
        };

        uid = lib.mkOption {
          type = lib.types.nullOr lib.types.int;
          default = null;
          description = "Optional fixed UID for the OpenCloud service user.";
        };

        gid = lib.mkOption {
          type = lib.types.nullOr lib.types.int;
          default = cfg.uid;
          description = "Optional fixed GID for the OpenCloud service group.";
        };
      };

      config = {
        sops.secrets = {
          "opencloud/oidc_client_id" = {
            owner = config.services.opencloud.user;
            group = config.services.opencloud.group;
          };
        };

        # static ids are needed for bindmount permissions
        users = {
          users.${config.services.opencloud.user} = lib.mkIf (cfg.uid != null) {
            uid = cfg.uid;
          };

          groups.${config.services.opencloud.group} = lib.mkIf (cfg.gid != null) {
            gid = cfg.gid;
          };
        };

        homelab.services.borg = {
          paths = [
            "/etc/opencloud" # configuration files with secrets
            cfg.mediaDir
          ];

          preHook = ''
            if ${systemctl} is-active --quiet opencloud.service; then
              ${pkgs.coreutils}/bin/touch ${marker}
              ${sudo} -n ${systemctl} stop opencloud.service
            else
              ${pkgs.coreutils}/bin/rm -f ${marker}
            fi
          '';

          postHook = ''
            if [ -e ${marker} ]; then
              ${pkgs.coreutils}/bin/rm -f ${marker}
              ${sudo} -n ${systemctl} start opencloud.service
            fi
          '';
        };

        services.opencloud = {
          enable = true;
          package = pkgsUnstable.opencloud;
          url = "https://${cfg.domain}";
          stateDir = cfg.mediaDir;

          environment = {
            PROXY_TLS = "false";

            OC_EXCLUDE_RUN_SERVICES = "idp";
            OC_OIDC_ISSUER = idpUrl;
            PROXY_OIDC_ISSUER = idpUrl;
            WEB_OIDC_AUTHORITY = idpUrl;
            WEB_OIDC_METADATA_URL = "${idpUrl}/.well-known/openid-configuration";
            WEB_OIDC_RESPONSE_TYPE = "code";
            WEB_OIDC_SCOPE = "openid profile email groups";
            PROXY_OIDC_REWRITE_WELLKNOWN = "true";
            PROXY_OIDC_ACCESS_TOKEN_VERIFY_METHOD = "none";
            PROXY_AUTOPROVISION_ACCOUNTS = "true";
            PROXY_AUTOPROVISION_CLAIM_USERNAME = "preferred_username";
            PROXY_AUTOPROVISION_CLAIM_EMAIL = "email";
            PROXY_AUTOPROVISION_CLAIM_DISPLAYNAME = "name";
            PROXY_AUTOPROVISION_CLAIM_GROUPS = "groups";
            PROXY_USER_OIDC_CLAIM = "preferred_username";
            PROXY_USER_CS3_CLAIM = "username";
            PROXY_ROLE_ASSIGNMENT_DRIVER = "oidc";
            PROXY_ROLE_ASSIGNMENT_OIDC_CLAIM = "opencloud_role";
            GRAPH_ASSIGN_DEFAULT_USER_ROLE = "false";
            GRAPH_USERNAME_MATCH = "none";

            WEB_OPTION_DISABLE_SPONSOR_LINK = "true";
          };

          # format:
          # oidc_client_id = |
          #   WEB_OIDC_CLIENT_ID=<client_id>
          #   PROXY_OIDC_CLIENT_ID=<client_id>
          environmentFile = config.sops.secrets."opencloud/oidc_client_id".path;
        };

        # create a cert for the external domain if overrideDomain is set
        security.acme.certs = lib.optionalAttrs (cfg.overrideDomain != null) {
          ${cfg.domain} = {
            reloadServices = [ "caddy.service" ];
            domain = cfg.domain;

            dnsProvider = "cloudflare";
            dnsResolver = "1.1.1.1:53";
            dnsAuthoritativePropagationCheck = true;
            dnsRecursivePropagationCheck = true;

            group = config.services.caddy.group;
            environmentFile = config.sops.secrets.cloudflare_api_token.path;
          };
        };

        # uses either the default internal subdomain or the external pangolin domain if overrideDomain is set
        services.caddy.virtualHosts."${cfg.domain}" = {
          useACMEHost = cfg.domain;

          extraConfig = ''
            header {
                Content-Security-Policy "connect-src 'self' ${idpUrl} wss://${config.homelab.services.pocket-id.domain};"
                defer
            }

            reverse_proxy http://127.0.0.1:${toString config.services.opencloud.port}
          '';
        };
      };
    };
}
