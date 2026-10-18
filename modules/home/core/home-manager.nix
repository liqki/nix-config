{ inputs, ... }:

{
  flake.modules.homeManager.home-manager =
    { primaryUser, ... }:
    {
      imports = [
        inputs.nix-private.homeModules.nix-private
      ];

      programs.home-manager.enable = true;

      home = {
        username = primaryUser;
        stateVersion = "26.05";
      };
    };
}
