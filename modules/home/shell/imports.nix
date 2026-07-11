{ config, ... }:

{
  flake.modules.homeManager.shell.imports = with config.flake.modules.homeManager; [
    direnv
    fzf
    git
    rbw
    ssh
    tmux
    zoxide
    zsh
  ];
}
