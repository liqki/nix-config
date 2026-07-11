flakeArgs: {
  flake.modules.homeManager.vicinae =
    { pkgs, ... }:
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
          # TODO: providers are not working atm
          providers = {
            "@mblode/store.raycast.google-search" = {
              preferences = {
                rememberSearchHistory = false;
              };
            };

            "@ShyAssassin/vicinae-extension-vscode-recents-0" = {
              preferences = {
                alias = "vs";
              };
            };
          };
        };

        extensions = with flakeArgs.inputs.vicinae-extensions.packages.${pkgs.stdenv.hostPlatform.system}; [
          # bluetooth
          nix
          port-killer
          # vscode-recents
        ];
      };
    };
}
