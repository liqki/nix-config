{
  flake.modules.nixos.nix =
    { primaryUser, ... }:
    {
      nixpkgs.config = {
        allowUnfree = true;
      };

      nix = {
        settings = {
          experimental-features = [
            "flakes"
            "nix-command"
          ];

          auto-optimise-store = true;

          warn-dirty = false;

          trusted-users = [
            "root"
            "@wheel"
            primaryUser
          ];
        };
      };
    };
}
