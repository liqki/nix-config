{ config, ... }:

{
  nixosHosts.nixda = {
    modules = [
      ./_nixos
    ]
    ++ (with config.flake.modules.nixos; [
      desktop
      laptop
      tailscale
    ]);

    homeManagerModules =
      [ ]
      ++ (with config.flake.modules.homeManager; [
        desktop
      ]);
  };
}
