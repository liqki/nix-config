{
  flake.modules.homeManager.zsh =
    { config, pkgs, ... }:
    {
      programs.zsh = {
        enable = true;

        enableCompletion = true;
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;

        history.size = 10000;
        history.ignoreAllDups = true;
        history.path = "${config.xdg.dataHome}/zsh/history";

        shellAliases = {
          ls = "ls --color";
          ll = "ls -lah";
          ".." = "cd ..";
          rebuild = "sudo nixos-rebuild switch --flake ~/.dotfiles#$(hostname)";
        };

        initContent = ''
          bindkey -e

          [[ ! -f ${./p10k.zsh} ]] || source ${./p10k.zsh}

          zstyle ':completion:*:descriptions' format '[%d]'

          # set list-colors to enable filename colorizing
          zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}

          # force zsh not to show completion menu, which allows fzf-tab to capture the unambiguous prefix
          zstyle ':completion:*' menu no

          # preview directory's content with eza when completing cd
          zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 --color=always $realpath'
          zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
          zstyle ':fzf-tab:complete:ls:*' fzf-preview 'cat $realpath'

          # use rbw's ssh-agent socket for ssh-agent
          export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/rbw/ssh-agent-socket"

          eval "$(direnv hook zsh)"
        '';

        plugins = with pkgs; [
          {
            name = "powerlevel10k";
            src = zsh-powerlevel10k;
            file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
          }
          {
            name = "fzf-tab";
            src = zsh-fzf-tab;
            file = "share/fzf-tab/fzf-tab.plugin.zsh";
          }
        ];
      };
    };
}
