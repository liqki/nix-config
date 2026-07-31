{ config, ... }:

{
  flake.modules.homeManager.shell.imports = with config.flake.modules.homeManager; [
    direnv
    fzf
    git
    ssh
    tmux
    zoxide
    zsh
  ];
}
