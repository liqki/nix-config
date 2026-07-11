{
  flake.modules.nixos.security = {
    security = {
      sudo = {
        enable = true;
        extraConfig = ''
          Defaults timestamp_timeout=30
        '';
      };
    };
  };
}
