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
            "editor.defaultFormatter" = "oxc.oxc-vscode";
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

            "json.schemaDownload.trustedDomains" = {
              "https://developer.microsoft.com/json-schemas/" = true;
              "https://json-schema.org/" = true;
              "https://json.schemastore.org/" = true;
              "https://raw.githubusercontent.com/devcontainers/spec/" = true;
              "https://raw.githubusercontent.com/microsoft/vscode/" = true;
              "https://schemastore.azurewebsites.net/" = true;
              "https://spec.openapis.org/" = true;
              "https://turborepo.dev" = true;
              "https://www.schemastore.org/" = true;
            };

            # prevent automatic changes to settings.json
            "extensions.autoUpdate" = "off";
            "extensions.autoCheckUpdates" = false;
            "update.mode" = "none";
            "settingsSync.enable" = false;
            "telemetry.telemetryLevel" = "off";
            "catppuccin.accentColor" = "mauve";
            "window.titleBarStyle" = "custom";
            "workbench.colorTheme" = "Catppuccin Mocha";
            "workbench.iconTheme" = "vscode-icons";
          };

          extensions = with pkgs.vscode-marketplace; [
            bierner.markdown-preview-github-styles
            bradlc.vscode-tailwindcss
            hashicorp.terraform
            jnoortheen.nix-ide
            mkhl.direnv
            nefrob.vscode-just-syntax
            oxc.oxc-vscode
            vscode-icons-team.vscode-icons
          ];
        };
      };

      # use vscode-icons instead of catppuccin icons
      catppuccin.vscode.profiles.default.icons = {
        enable = false;
      };

      # formatting for nix
      home.packages = with pkgs; [
        nil
        nixfmt
      ];
    };
}
