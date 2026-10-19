{
  flake.modules.nixos.pocket-id =
    {
      config,
      lib,
      pkgsUnstable,
      private,
      ...
    }:

    let
      service = "pocket-id";
      cfg = config.homelab.services.${service};
      baseDomain = config.homelab.services.caddy.domain;
    in
    {
      options.homelab.services.${service} = {
        subdomain = lib.mkOption {
          type = lib.types.str;
          default = "auth";
        };
      };

      config = {
        sops.secrets = {
          "pocket_id/encryption_key" = {
            owner = config.services.pocket-id.user;
            group = config.services.pocket-id.group;
          };
        };

        # required for smtp password file access
        users.users.pocket-id.extraGroups = [
          "smtp"
        ];

        services.pocket-id = {
          enable = true;
          package = pkgsUnstable.pocket-id;

          credentials = {
            ENCRYPTION_KEY = config.sops.secrets."pocket_id/encryption_key".path;
          };

          settings = {
            APP_URL = "https://${cfg.subdomain}.${baseDomain}";
            TRUST_PROXY = true;
            PORT = 1411;
            UI_CONFIG_DISABLED = true;
            ALLOW_USER_SIGNUPS = "withToken";

            SMTP_HOST = private.smtp.host;
            SMTP_PORT = private.smtp.port;
            SMTP_USER = private.smtp.user;
            SMTP_PASSWORD_FILE = config.sops.secrets."smtp/password".path;
            SMTP_TLS = "starttls";
            SMTP_FROM = private.smtp.from;
            EMAIL_LOGIN_NOTIFICATION_ENABLED = false;
            EMAIL_ONE_TIME_ACCESS_AS_ADMIN_ENABLED = true;
            EMAIL_VERIFICATION_ENABLED = true;
          };
        };

        services.caddy.virtualHosts."${cfg.subdomain}.${baseDomain}" = {
          useACMEHost = baseDomain;
          extraConfig = ''
            reverse_proxy 127.0.0.1:${toString config.services.pocket-id.settings.PORT}
          '';
        };
      };
    };
}
