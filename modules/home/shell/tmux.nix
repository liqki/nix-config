{
  flake.modules.homeManager.tmux =
    { pkgs, ... }:
    {
      programs.tmux = {
        enable = true;

        baseIndex = 1;
        disableConfirmationPrompt = true;
        keyMode = "vi";
        newSession = true;
        secureSocket = true;
        shell = "${pkgs.zsh}/bin/zsh";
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
        '';
      };

      # theming
      catppuccin.tmux.extraConfig = ''
        # show window name instead of hostname in status bar
        set -g @catppuccin_window_text " #W"
        set -g @catppuccin_window_default_text " #W"
        set -g @catppuccin_window_current_text " #W"

        set -g @catppuccin_window_status_style "rounded"
        set -g status-right-length 100
        set -g status-left-length 100
        set -g status-left ""
        set -g status-right "#{E:@catppuccin_status_application}"
        set -g @catppuccin_date_time_text " %H:%M"
        set -ag status-right "#{E:@catppuccin_status_date_time}"
      '';
    };
}
