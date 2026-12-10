{ inputs, ... }:

{
  flake.modules.nixos.nix =
    { pkgs, primaryUser, ... }:
    {
      # allow using unstable packages for certain services
      _module.args.pkgsUnstable = import inputs.nixpkgs-unstable {
        system = pkgs.stdenv.hostPlatform.system;
        config = pkgs.config;
      };

      nixpkgs = {
        config = {
          allowUnfree = true;
        };

        overlays = [
          inputs.nix-vscode-extensions.overlays.default
        ];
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
