{
  flake.modules.homeManager.vscode =
    { pkgs, pkgsUnstable, ... }:
    {
      programs.vscode = {
        enable = true;
        package = pkgsUnstable.vscode;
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
            # personal settings (theme is managed via cattpuccin module)
            "explorer.confirmDragAndDrop" = false;
            "editor.stickyScroll.enabled" = false;
            "editor.formatOnSave" = true;
            "editor.defaultFormatter" = "esbenp.prettier-vscode";
            "editor.selectionHighlight" = false;
            "editor.semanticHighlighting.enabled" = true;
            "editor.minimap.enabled" = false;
            "editor.fontFamily" = "Fira Code";
            "workbench.startupEditor" = "none";
            "git.enableSmartCommit" = true;
            "git.confirmSync" = false;
            "terminal.integrated.minimumContrastRatio" = 1;

            # language formatting
            "[terraform]" = {
              "editor.defaultFormatter" = "hashicorp.terraform";
            };

            "[just]" = {
              "editor.defaultFormatter" = "nefrob.vscode-just-syntax";
            };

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
            "extensions.autoUpdate" = "off";
            "extensions.autoCheckUpdates" = false;
            "update.mode" = "none";
            "settingsSync.enable" = false;
            "telemetry.telemetryLevel" = "off";
            "catppuccin.accentColor" = "mauve";
            "window.titleBarStyle" = "custom";
            "workbench.colorTheme" = "Catppuccin Mocha";
            "workbench.iconTheme" = "catppuccin-mocha";
          };

          extensions = with pkgs.vscode-extensions; [
            bierner.markdown-preview-github-styles
            esbenp.prettier-vscode
            hashicorp.terraform
            jnoortheen.nix-ide
            mkhl.direnv
            nefrob.vscode-just-syntax
          ];
        };
      };
    };
}
