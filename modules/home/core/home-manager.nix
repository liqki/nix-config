{ inputs, ... }:

{
  flake.modules.homeManager.home-manager =
    { pkgs, primaryUser, ... }:
    {
      imports = [
        inputs.sops-nix.homeManagerModules.sops
      ];

      # allow using unstable packages for certain packages
      _module.args.pkgsUnstable = import inputs.nixpkgs-unstable {
        system = pkgs.stdenv.hostPlatform.system;
        config = pkgs.config;
      };

      programs.home-manager.enable = true;

      home = {
        username = primaryUser;
        stateVersion = "26.05";
      };
    };
}
