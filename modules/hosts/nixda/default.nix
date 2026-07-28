{ config, inputs, ... }:

{
  nixosHosts.nixda = {
    primaryUser = "leon";
    fullName = "Leon";
    hashedPassword = inputs.nix-private.lib.private.hosts.nixda.password;
    system = "x86_64-linux";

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
        rbw
      ]);
  };
}
