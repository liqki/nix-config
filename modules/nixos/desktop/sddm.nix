{
  flake.modules.nixos.sddm =
    { pkgs, ... }:
    let
      sddm-astronaut = (
        pkgs.sddm-astronaut.override {
          embeddedTheme = "pixel_sakura";
        }
      );
    in
    {
      environment.systemPackages = [ sddm-astronaut ];

      services.displayManager.sddm = {
        enable = true;
        wayland.enable = true;
        extraPackages = with pkgs; [
          kdePackages.qtmultimedia
        ];
        theme = "sddm-astronaut-theme";
      };
    };
}
