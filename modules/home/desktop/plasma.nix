{ inputs, ... }:

{
  flake.modules.homeManager.plasma =
    { pkgs, ... }:
    let
      wallpaper = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/orangci/walls-catppuccin-mocha/master/tree.jpg";
        sha256 = "sha256-e8dA5dlgoDDj7eUQEv8go6DaHkaeqwpygtU6wiAGCck=";
      };
    in
    {
      imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

      programs.plasma = {
        enable = true;

        workspace = {
          lookAndFeel = "org.kde.breezedark.desktop";
          colorScheme = "CatppuccinMocha";
          iconTheme = "Catppuccin-Mocha";
          wallpaper = wallpaper;
        };

        kscreenlocker.appearance.wallpaper = wallpaper;

        session.general.askForConfirmationOnLogout = false;

        fonts = {
          general = {
            family = "FiraCode Nerd Font";
            pointSize = 10;
          };
        };

        hotkeys.commands = {
          toggle-vicinae = {
            name = "Toggle Vicinae";
            key = "Meta+Space";
            command = "vicinae toggle";
          };
        };

        panels = [
          {
            height = 44;
            hiding = "none";
            lengthMode = "fit";
            location = "bottom";

            widgets = [
              {
                kickoff = {
                  sortAlphabetically = true;
                  icon = "nix-snowflake";
                };
              }
              {
                iconTasks = {
                  launchers = [
                    "applications:Alacritty.desktop"
                    "preferred://filemanager"
                    "applications:zen-twilight.desktop"
                    "applications:code.desktop"
                  ];
                };
              }
              {
                systemTray.items = {
                  shown = [
                    "org.kde.plasma.networkmanagement"
                    "org.kde.plasma.volume"
                    "org.kde.plasma.battery"
                  ];
                  hidden = [
                    "org.kde.plasma.clipboard"
                    "org.kde.plasma.notifications"
                    "org.kde.plasma.bluetooth"
                    "org.kde.plasma.brightness"
                    "org.kde.merkuro.contact.applet"
                    "vicinae"
                  ];
                };
              }
            ];
          }
        ];
      };
    };
}
