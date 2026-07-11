{
  flake.modules.homeManager.rbw =
    {
      config,
      pkgs,
      primaryUser,
      ...
    }:
    {
      programs.rbw = {
        enable = true;

        settings = {
          base_url = "https://vaultwarden.${config.private.internal_domain}";
          email = config.private.users.${primaryUser}.email;
          pinentry = pkgs.pinentry-qt;
        };
      };
    };
}
