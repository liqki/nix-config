{
  flake.modules.nixos.desktop =
    { pkgs, primaryUser, ... }:
    {
      fonts.packages = with pkgs; [
        nerd-fonts.fira-code
      ];

      services.xserver.enable = true;

      services.printing.enable = true;

      services.desktopManager.plasma6.enable = true;

      services.xserver.xkb = {
        layout = "de";
        variant = "";
      };
    };
}
