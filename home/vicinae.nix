{ pkgs, inputs, ... }:

{
  programs.vicinae = {
    enable = true;
    package = pkgs.vicinae;

    systemd = {
      enable = true;
      autoStart = true;
    };

    settings = {
      close_on_focus_loss = true;
      consider_preedit = true;
      pop_to_root_on_close = true;
      favicon_service = "twenty";
      search_files_in_root = true;
      font = {
        normal = {
          size = 12;
          family = "FiraCode Nerd Font";
        };
      };
      theme = {
        dark = {
          name = "catppuccin-mocha";
          icon_theme = "default";
        };
      };
      # providers = {
      #   "@mblode/store.raycast.google-search:index" = {
      #     enable = true;
      #     rememberSearchHistory = false;
      #   };
      # };
    };

    extensions = with inputs.vicinae-extensions.packages.${pkgs.stdenv.hostPlatform.system}; [
      # bluetooth
      nix
      port-killer
      vscode-recents
    ];
  };
}
