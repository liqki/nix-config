{ pkgs, ... }:

let
  tokyo-night = pkgs.tmuxPlugins.mkTmuxPlugin {
    pluginName = "tokyo-night";
    version = "unstable-2023-01-06";
    src = pkgs.fetchFromGitHub {
      owner = "janoamaral";
      repo = "tokyo-night-tmux";
      rev = "master";
      sha256 = "sha256-3rMYYzzSS2jaAMLjcQoKreE0oo4VWF9dZgDtABCUOtY=";
    };
  };
in
{
  programs.tmux = {
    enable = true;

    baseIndex = 1;
    disableConfirmationPrompt = true;
    keyMode = "vi";
    newSession = true;
    secureSocket = true;
    shell = "${pkgs.zsh}/bin/zsh";
    shortcut = "a";
    terminal = "screen-256color";

    plugins = with pkgs.tmuxPlugins; [
      yank
      sensible
    ];

    extraConfig = ''
      set -as terminal-features ",xterm-256color:RGB"
      set -g mouse on

      # use alt-arrow keys without prefix key to switch panes
      bind -n M-Left select-pane -L
      bind -n M-Right select-pane -R
      bind -n M-Up select-pane -U
      bind -n M-Down select-pane -D

      # shift arrow to switch windows
      bind -n S-Left  previous-window
      bind -n S-Right next-window

      set -g @tokyo-night-tmux_window_id_style hsquare
      set -g @tokyo-night-tmux_show_datetime 0

      run-shell ${tokyo-night}/share/tmux-plugins/tokyo-night/tokyo-night.tmux
    '';
  };
}
