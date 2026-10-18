{
  flake.modules.nixos.desktop =
    { pkgs, primaryUser, ... }:
    {
      fonts.packages = with pkgs; [
        nerd-fonts.fira-code
      ];

      # needed for onlyoffice to find the fonts https://github.com/NixOS/nixpkgs/issues/373521#issuecomment-2588283507
      system.userActivationScripts = {
        copy-fonts-local-share = {
          text = ''
            rm -rf ~/.local/share/fonts
            mkdir -p ~/.local/share/fonts
            cp ${pkgs.corefonts}/share/fonts/truetype/* ~/.local/share/fonts/
            chmod 544 ~/.local/share/fonts
            chmod 444 ~/.local/share/fonts/*
          '';
        };
      };

      services.xserver.enable = true;

      services.printing.enable = true;

      services.desktopManager.plasma6.enable = true;

      services.xserver.xkb = {
        layout = "de";
        variant = "";
      };
    };
}
