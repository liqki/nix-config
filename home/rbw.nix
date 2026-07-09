{ config, pkgs, ... }:

{
  programs.rbw = {
    enable = true;

    settings = {
      base_url = "https://vaultwarden.${config.private.internal_domain}";
      email = config.private.email;
      pinentry = pkgs.pinentry-qt;
    };
  };
}
