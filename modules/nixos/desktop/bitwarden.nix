{
  flake.modules.nixos.bitwarden =
    {
      pkgsUnstable,
      ...
    }:
    {
      environment.systemPackages = with pkgsUnstable; [
        bitwarden-desktop
      ];

      # TODO: add ssh config with identities only to fix auth failures when using bitwarden agent

      environment.sessionVariables = {
        # use bitwardens's ssh-agent socket for ssh-agent
        SSH_AUTH_SOCK = "$HOME/.bitwarden-ssh-agent.sock";
      };
    };
}
