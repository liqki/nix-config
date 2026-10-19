{ inputs, ... }:

{
  flake.modules.homeManager.home-manager =
    { primaryUser, ... }:
    {
      imports = [
        inputs.sops-nix.homeManagerModules.sops
      ];

      programs.home-manager.enable = true;

      home = {
        username = primaryUser;
        stateVersion = "26.05";
      };
    };
}
