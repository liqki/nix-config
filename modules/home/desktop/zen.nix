flakeArgs: {
  flake.modules.homeManager.zen =
    { config, ... }:
    {
      imports = [ flakeArgs.inputs.zen-browser.homeModules.twilight ];

      programs.zen-browser = {
        enable = true;
        setAsDefaultBrowser = true;

        profiles.default = {
          mods = [
            "c01d3e22-1cee-45c1-a25e-53c0f180eea8" # Ghost Tabs
            "e74cb40a-f3b8-445a-9826-1b1b6e41b846" # Custom UI Font
          ];

          spacesForce = true;
          spaces = {
            "Default" = {
              id = "default";
              position = 1000;
              theme = {
                type = "gradient";
                colors = [
                  {
                    red = 30;
                    green = 30;
                    blue = 46;
                  }
                ];
              };
            };
          };

          pinsForce = true;
          pinsForceAction = "remove";
          pins = {
            "Proxmox" = {
              id = "proxmox";
              url = "https://${config.private.internal_domain}";
              position = 0;
              isEssential = true;
            };
            "Forgejo" = {
              id = "forgejo";
              url = "https://git.${config.private.internal_domain}";
              position = 1;
              isEssential = true;
            };
            "GitHub" = {
              id = "github";
              url = "https://github.com";
              position = 2;
              isEssential = true;
            };
          };

          # find shortcut IDs in ~/.config/zen/default/zen-keyboard-shortcuts.json
          keyboardShortcuts = [
            {
              id = "zen-compact-mode-toggle";
              key = "b";
              modifiers = {
                control = true;
              };
            }
            {
              id = "viewBookmarksSidebarKb";
              disabled = true;
            }
            {
              id = "key_quitApplication";
              disabled = true;
            }
          ];
          # about:config zen.keyboard.shortcuts.version
          keyboardShortcutsVersion = 19;
        };

        policies =
          let
            mkExtensionSettings = builtins.mapAttrs (
              _: pluginId: {
                install_url = "https://addons.mozilla.org/firefox/downloads/latest/${pluginId}/latest.xpi";
                installation_mode = "force_installed";
              }
            );
          in
          {
            DisableAppUpdate = true;
            DisableTelemetry = true;
            DisablePocket = true;

            DisableFirefoxAccounts = true;
            PasswordManagerEnabled = false;
            AutofillAddressEnabled = false;
            AutofillCreditCardEnabled = false;

            ExtensionSettings = mkExtensionSettings {
              "uBlock0@raymondhill.net" = "ublock-origin";
              "{446900e4-71c2-419f-a6a7-df9c091e268b}" = "bitwarden-password-manager";
            };
          };
      };
    };
}
