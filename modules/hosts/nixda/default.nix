{ config, inputs, ... }:

let
  private = inputs.nix-private.lib.private;
in
{
  nixosHosts.nixda = {
    primaryUser = "leon";
    fullName = "Leon";
    hashedPassword = private.hosts.nixda.password;
    sopsKey = "age";
    system = "x86_64-linux";

    modules = [
      ./_nixos
    ]
    ++ (with config.flake.modules.nixos; [
      desktop
      docker
      laptop
      tailscale
    ]);

    homeManagerModules = [
      ./_home
    ]
    ++ (with config.flake.modules.homeManager; [
      desktop
      opencode
    ]);
  };
}
