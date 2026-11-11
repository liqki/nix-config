{
  flake.modules.nixos.tailscale =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.misc.services.tailscale;
    in
    {
      options.misc.services.tailscale = {
        authKeyFile = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
        };
      };

      config = {
        services.tailscale = {
          enable = true;
          authKeyFile = lib.mkIf (cfg.authKeyFile != null) cfg.authKeyFile;
        };
      };
    };
}
