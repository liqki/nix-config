{
  flake.modules.nixos.jellyfin =
    {
      config,
      lib,
      pkgsUnstable,
      ...
    }:

    let
      service = "jellyfin";
      cfg = config.homelab.services.${service};
      baseDomain = config.homelab.services.caddy.domain;
    in
    {
      options.homelab.services.${service} = {
        mediaDir = lib.mkOption {
          type = lib.types.path;
          default = "/var/lib/jellyfin";
        };

        subdomain = lib.mkOption {
          type = lib.types.str;
          default = service;
        };

        uid = lib.mkOption {
          type = lib.types.nullOr lib.types.int;
          default = null;
          description = "Optional fixed UID for the Immich service user.";
        };

        gid = lib.mkOption {
          type = lib.types.nullOr lib.types.int;
          default = cfg.uid;
          description = "Optional fixed GID for the Immich service group.";
        };

        renderDevice = lib.mkOption {
          type = lib.types.str;
          default = "/dev/dri/renderD128";
        };
      };

      config = {
        # static ids are needed for bindmount permissions
        users = {
          users.${config.services.jellyfin.user} = {
            extraGroups = [
              "video"
              "render"
            ];
          }
          // lib.optionalAttrs (cfg.uid != null) {
            uid = cfg.uid;
          };

          groups.${config.services.jellyfin.group} = lib.mkIf (cfg.gid != null) {
            gid = cfg.gid;
          };
        };

        # hardware acceleration for transcoding
        systemd.services.jellyfin.environment.LIBVA_DRIVER_NAME = "iHD";
        environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

        hardware.graphics = {
          enable = true;

          extraPackages = with pkgsUnstable; [
            intel-media-driver
          ];
        };

        services.jellyfin = {
          enable = true;
          package = pkgsUnstable.jellyfin;
          dataDir = cfg.mediaDir;

          hardwareAcceleration = {
            enable = true;
            type = "qsv";
            device = cfg.renderDevice;
          };
        };

        services.caddy.virtualHosts."${cfg.subdomain}.${baseDomain}" = {
          useACMEHost = baseDomain;
          extraConfig = ''
            reverse_proxy http://127.0.0.1:8096
          '';
        };
      };
    };
}
