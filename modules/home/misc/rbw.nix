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

      # TODO: add ssh config with identities only to fix auth failures when using rbw agent

      home.sessionVariables = {
        # use rbw's ssh-agent socket for ssh-agent
        SSH_AUTH_SOCK = "$XDG_RUNTIME_DIR/rbw/ssh-agent-socket";
      };
    };
}
