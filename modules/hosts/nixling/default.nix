{ config, inputs, ... }:

{
  nixosHosts.nixling = {
    primaryUser = "leon";
    fullName = "Leon";
    hashedPassword = inputs.nix-private.lib.private.hosts.nixling.password;
    system = "x86_64-linux";

    sshKeys = [
      inputs.nix-private.lib.private.internal_key
    ];

    modules = [
      ./_nixos
    ]
    ++ (with config.flake.modules.nixos; [
      server
    ]);
  };
}
