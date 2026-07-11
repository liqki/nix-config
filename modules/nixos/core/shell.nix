{
  flake.modules.nixos.shell =
    { pkgs, primaryUser, ... }:
    {
      programs.zsh.enable = true;
      users.users.${primaryUser}.shell = pkgs.zsh;
    };
}
