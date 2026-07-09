{ pkgs, ... }:

{
  fonts.fontconfig.enable = true;
  home.packages = with pkgs; [
    nil
    nixfmt # needed for nix language formatting
    nerd-fonts.fira-code
  ];

  # TODO: Catppuccin VS Code + TMUX theme (catppuccin-nix) (commit vorher)
  programs.vscode = {
    enable = true;
    mutableExtensionsDir = false;

    profiles.default = {
      keybindings = [
        {
          key = "ctrl+[Backslash]";
          command = "editor.action.commentLine";
          when = "editorTextFocus && !editorReadonly";
        }
      ];

      userSettings = {
        # personal settings
        "workbench.colorTheme" = "Atomize";
        "workbench.iconTheme" = "vscode-icons";
        "explorer.confirmDragAndDrop" = false;
        "editor.stickyScroll.enabled" = false;

        "editor.formatOnSave" = true;
        "editor.defaultFormatter" = "esbenp.prettier-vscode";
        "editor.selectionHighlight" = false;
        "editor.minimap.enabled" = false;
        "editor.fontFamily" = "Fira Code";

        # nix language support and formatting
        "[nix]" = {
          "editor.defaultFormatter" = "jnoortheen.nix-ide";
        };
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "nil";
        "nix.serverSettings" = {
          "nil" = {
            "formatting" = {
              "command" = [ "nixfmt" ];
            };
          };
        };

        "update.showReleaseNotes" = false;
        "update.showPostInstallInfo" = false;
        "vsicons.dontShowNewVersionMessage" = true;

        # prevent automatic changes to settings.json
        "extensions.autoUpdate" = false;
        "extensions.autoCheckUpdates" = false;
        "update.mode" = "none";
        "settingsSync.enable" = false;
        "telemetry.telemetryLevel" = "off";
      };

      extensions = with pkgs.vscode-extensions; [
        emroussel.atomize-atom-one-dark-theme
        vscode-icons-team.vscode-icons
        esbenp.prettier-vscode
        jnoortheen.nix-ide
      ];
    };
  };
}
