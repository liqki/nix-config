{
  flake.modules.nixos.packages =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        age
        fastfetch
        git
        sops
        unzip
        usbutils
        zip
      ];
    };
}
